#!/usr/bin/env python3
"""Pricing helpers for update-model-pricing.

  price.py token 2.5 | per1m 0.0000025        unit conversion (spot checks)
  price.py aws [--out patch.json] [--dir DIR]  compare aws.* prices with AWS's public price lists

`aws` downloads the two public Bedrock price lists (see _providers/aws.md, Pricing), keeps us-east-1 on-demand
standard rows (the "global" rows where they exist; no batch / flex / priority / 1h-TTL / provisioned rows),
matches them to aws.* files by model ID first (the overrideName, found in the Mantle usage types and in some `model`
values), then by vendor + displayName, and compares against the row class the file's route needs: mantle (an
upstream endpoint on bedrock-mantle), global (`global.` ID), geo (`us.` / `eu.` / `apac.`) or regional (bare ID).
A file whose class has no row is reported (SCOPE), never compared with another class. With --out it writes a
patch for `scripts/audit.py apply` covering only flat prices that differ. Not covered, reported for the agent:
unmatched models, long-context rates (the threshold is not in the list) and conditional prices. Exit 0 done, 2 a list could not be fetched or its shape changed.
"""
import argparse
import json
import re
import sys
import urllib.request
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "scripts"))
import _lib as L  # noqa: E402

BASE = "https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/{}/current/index.json"
OFFERS = ("AmazonBedrockFoundationModels", "AmazonBedrock")
# Row shapes differ between old and new Bedrock entries, so the kind comes from the usage type text, not `inferenceType`.
STANDARD_TIERS = (None, "", "standard", "global-standard")
# What a file's route accepts, in order: an in-Region (bare ID) model priced only on Mantle is priced at the Mantle row.
ACCEPT = {"global": ("global",), "geo": ("geo", "regional"), "regional": ("regional", "mantle"), "mantle": ("mantle",)}


def row_kind(usage: str) -> str | None:
    u = re.sub(r"[^a-z]", "", usage.lower())
    if "cacheread" in u:
        return "cacheRead"
    if "cachewrite" in u:
        return "cacheWrite"
    if "input" in u:
        return "prompt"
    if "output" in u:
        return "completion"
    return None
SKIP = ("ultrafast", "batch", "flex", "priority", "provisioned", "1h", "latency", "custom", "reserved", "tpm", "guardrail", "image", "video")


def norm(s: str) -> str:
    return re.sub(r"[^a-z0-9]", "", s.lower())


def norm_id(s: str) -> str:
    """`global.anthropic.claude-haiku-4-5-20251001-v1:0` -> `anthropic.claude-haiku-4-5-20251001`."""
    return re.sub(r"-v\d+(:\d+)?$", "", re.sub(r"^(global|us|eu|apac)\.", "", s.lower()))


ID_IN_MODEL = re.compile(r"^[a-z0-9-]+\.[a-z0-9._-]+$")
ID_IN_USAGE = re.compile(r"^[A-Z0-9]+-([a-z0-9][a-z0-9._-]*?)-mantle-")


def row_class(usage: str) -> str:
    """Which price a row is: global (CRIS, also the Mantle `...-global-standard` rows), geo (US/EU/APAC CRIS),
    mantle (bedrock-mantle in-Region), else regional (in-Region)."""
    u = usage.lower()
    return "global" if "global" in u else "geo" if "geo" in u else "mantle" if "mantle" in u else "regional"


def expected_class(m: "L.Model") -> str:
    """The row class a file's price should match: its route decides, not a preference."""
    if any("bedrock-mantle" in str(u.get("endpoint", "")) for u in (m.spec.get("upstreams") or []) if isinstance(u, dict)):
        return "mantle"
    ov = m.override or ""
    return "global" if ov.startswith("global.") else "geo" if re.match(r"^(us|eu|apac)\.", ov) else "regional"


def load_offer(name: str, directory: Path) -> dict:
    path = directory / f"{name}.json"
    if not path.exists():
        with urllib.request.urlopen(BASE.format(name), timeout=120) as r:
            path.write_bytes(r.read())
    data = json.loads(path.read_text())
    if not {"products", "terms"} <= set(data) or "OnDemand" not in data["terms"]:
        raise ValueError(f"{name}: unexpected price list shape")
    return data


def extract(data: dict, by_id: dict, by_name: dict) -> None:
    """Add us-east-1 standard rows to by_id (model ID from the usagetype or `model`) and by_name (provider + model):
    {key: {(field, tier, class): USD per 1M}}. Batch, flex, priority, 1h-TTL, reserved and provisioned rows are skipped;
    of duplicate rows the higher price is kept (standard vs other tiers)."""
    for sku, p in data["products"].items():
        a = p.get("attributes", {})
        raw = a.get("usagetype", "")
        usage = raw.split(":")[-1].lower()
        kind = row_kind(usage)
        if (a.get("regionCode") != "us-east-1" or kind is None or "model" not in a or any(s in usage for s in SKIP)
                or a.get("service_tier") not in STANDARD_TIERS):
            continue
        dims = [d for o in data["terms"]["OnDemand"].get(sku, {}).values() for d in o["priceDimensions"].values()]
        if len(dims) != 1 or dims[0]["unit"] not in ("1M tokens", "1K tokens"):
            continue
        price = Decimal(dims[0]["pricePerUnit"]["USD"]) * (1000 if dims[0]["unit"] == "1K tokens" else 1)
        slot = (kind, "long" if "long_ctx" in usage else "short", row_class(raw))
        keys = []
        mid = ID_IN_USAGE.match(raw) or (ID_IN_MODEL.match(a["model"].lower()) and None)
        if mid:
            keys.append((by_id, norm_id(mid.group(1))))
        elif ID_IN_MODEL.match(a["model"].lower()):
            keys.append((by_id, norm_id(a["model"])))
        for nm in name_variants(a["model"], a.get("provider", "")):
            keys.append((by_name, nm))
        for table, key in keys:
            row = table.setdefault(key, {"model": a["model"], "rows": {}})
            if slot not in row["rows"] or price > row["rows"][slot]:
                row["rows"][slot] = price


def name_variants(model: str, vendor: str) -> set[str]:
    """Normalized spellings of a name: as is, without the vendor word ("OpenAI GPT-5.5"), without "Instruct"."""
    base = {norm(model)}
    v = norm(vendor)
    if v and norm(model).startswith(v):
        base.add(norm(model)[len(v):])
    return base | {b.replace("instruct", "") for b in base}


def find_facts(m: "L.Model", by_id: dict, by_name: dict):
    """The model's rows: by ID first (the `overrideName`), then by vendor + displayName. None if neither matches uniquely."""
    hit = by_id.get(norm_id(m.override or ""))
    if hit is not None:
        return hit, "id"
    dn = m.spec.get("displayName", "")
    cands = {id(v): v for name in name_variants(dn, m.spec.get("author", "")) if (v := by_name.get(name)) is not None}
    return (next(iter(cands.values())), "name") if len(cands) == 1 else (None, None)


def cmd_aws(args) -> int:
    directory = Path(args.dir)
    directory.mkdir(parents=True, exist_ok=True)
    by_id: dict = {}
    by_name: dict = {}
    try:
        for name in OFFERS:
            extract(load_offer(name, directory), by_id, by_name)
        if args.model:  # a model that is not in the catalog yet (add-model): print its standard rows
            hit = by_id.get(norm_id(args.model)) or next((v for k, v in by_name.items() if norm(args.model) == k), None)
            if hit is None:
                print(f"no standard us-east-1 row for {args.model!r} in the price lists; read the model card Pricing section")
                return 2
            print(f"{hit['model']}  (USD per 1M tokens, us-east-1, standard tier; kind / short|long / route class)")
            for (kind, tier, cls), price in sorted(hit["rows"].items()):
                print(f"  {kind:<12} {tier:<5} {cls:<8} {price.normalize():f}")
            return 0
    except Exception as err:
        print(f"cannot read the AWS price lists: {err}", file=sys.stderr)
        return 2
    patch, unmatched, tiered, scoped, diffs = [], [], [], [], []
    same = 0
    via = {"id": 0, "name": 0}
    done = set()
    for m in L.load_models():
        if m.prefix != "aws" or m.status == "eol" or m.override in done:
            continue
        done.add(m.override)
        pricing = m.spec.get("pricing")
        facts, how = find_facts(m, by_id, by_name)
        if facts is None or not isinstance(pricing, dict):
            unmatched.append(f"{m.name} ({m.spec.get('displayName')})")
            continue
        via[how] += 1
        want = expected_class(m)
        rows = facts["rows"]
        for kind in ("prompt", "completion", "cacheRead", "cacheWrite"):
            cur = pricing.get(kind)
            if cur is None:
                continue  # fields absent in the file are not added (skill rule)
            cls = next((c for c in ACCEPT[want] if (kind, "short", c) in rows), None)
            have = {c: format(v.normalize(), "f") for (k, tr, c), v in rows.items() if k == kind and tr == "short"}
            if cls is None:
                scoped.append(f"{m.name}.{kind}: file is {want} ({m.override}); " + (f"the list has no {'/'.join(ACCEPT[want])} row, only {have} (per 1M)" if have else "the list has no such row"))
                continue
            short, long_ = rows[(kind, "short", cls)], rows.get((kind, "long", cls))
            want = cls
            if isinstance(cur, dict):
                # conditional in the catalog: compare the branches with the short row and, for a token tier, the long row
                br = (cur.get("test") or {}), cur.get("ifTrue"), cur.get("ifFalse")
                if not (isinstance(br[1], str) and isinstance(br[2], str)):
                    tiered.append(f"{m.name}.{kind}: nested conditional price; agent compares ({want} row {short})")
                    continue
                pairs = [(br[2], short)] + ([(br[1], long_)] if br[0].get("field") == "promptTokens" and long_ is not None else [])
                if br[0].get("field") == "promptTokens" and long_ is None:
                    tiered.append(f"{m.name}.{kind}: tier in the catalog but no long-context row in the list; agent compares")
                    continue
                if all(Decimal(L.token_to_per1m(c)) == v for c, v in pairs):
                    same += 1
                    continue
                new_val = {"test": br[0], "ifTrue": format((long_ if long_ is not None else Decimal(L.token_to_per1m(br[1]))).normalize(), "f"), "ifFalse": format(short.normalize(), "f")}
                diffs.append(f"{m.name}.{kind}: catalog {L.token_to_per1m(br[2])}/{L.token_to_per1m(br[1])} vs list {new_val['ifFalse']}/{new_val['ifTrue']} ({want} row, short/long per 1M)")
                patch.append({"target": m.override, "path": f"spec.pricing.{kind}", "value": new_val, "source": f"AWS Bedrock price list us-east-1, {want} row ({facts['model']})"})
                continue
            if long_ is not None:
                tiered.append(f"{m.name}.{kind}: the list has a long-context rate but the catalog price is flat; agent sets the tier ({want} row {short})")
                continue
            if Decimal(L.token_to_per1m(cur)) == short:
                same += 1
                continue
            val = format(short.normalize(), "f")
            diffs.append(f"{m.name}.{kind}: catalog {L.token_to_per1m(cur)} vs list {val} ({want} row, per 1M, {facts['model']})")
            patch.append({"target": m.override, "path": f"spec.pricing.{kind}", "value": val, "source": f"AWS Bedrock price list us-east-1, {want} row ({facts['model']})"})
    print(f"matched by ID: {via['id']}, by name: {via['name']}; fields equal: {same}; differing: {len(diffs)}; "
          f"no row for the file's endpoint: {len(scoped)}; tiered/conditional for the agent: {len(tiered)}; unmatched: {len(unmatched)}")
    for label, items in (("DIFF", diffs), ("SCOPE", scoped), ("TIER", tiered), ("UNMATCHED", unmatched)):
        for item in items:
            print(f"  {label} {item}")
    if args.out:
        Path(args.out).write_text(json.dumps(patch, indent=1))
        print(f"patch with {len(patch)} entr(ies) written to {args.out}; review it, then scripts/audit.py apply")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name in ("token", "per1m"):
        p = sub.add_parser(name)
        p.add_argument("value")
        p.set_defaults(fn=lambda a, n=name: print(L.per1m_to_token(a.value) if n == "token" else L.token_to_per1m(a.value)) or 0)
    p = sub.add_parser("aws")
    p.add_argument("--out")
    p.add_argument("--model", help="print the standard rows of one upstream ID (a model not in the catalog yet) and exit")
    p.add_argument("--dir", default="/tmp/aws-pricing", help="download cache (outside the repo)")
    p.set_defaults(fn=cmd_aws)
    args = ap.parse_args()
    return args.fn(args)


if __name__ == "__main__":
    sys.exit(main())
