#!/usr/bin/env python3
"""Lifecycle helpers for update-model-status.

  python .agents/skills/update-model-status/scripts/status.py due [--today YYYY-MM-DD]      (no network)
  python .agents/skills/update-model-status/scripts/status.py cards [--out patch.json] [--dir DIR] [--today YYYY-MM-DD]
  python .agents/skills/update-model-status/scripts/status.py date-ms YYYY-MM-DD

`cards` (AWS, network): downloads every Bedrock model card linked from `model-cards.html` (cached in --dir,
outside the repo), reads `Model lifecycle` / `Legacy date` / `Model EOL date`, matches each `aws.*` file on its
`overrideName` and prints MISMATCH lines (status or dates differ from the card) and NO-CARD lines. The card is
the authority (the lifecycle page omits models). `--out` writes an `audit.py apply` patch for the forward
moves and the date corrections; a backward move is printed as REVIEW and never patched (needs a human
or `"revert": true` with the card as source). GovCloud dates in parentheses are ignored.

`due` lists what needs attention from the catalog alone: eos with a past endOfService (-> eol),
any model whose endOfService passed, models without a status label, eos/eol without published dates,
entries that contradict the status definitions (ga with a deprecationDate; eos whose deprecationDate is
still ahead; eol whose endOfService is still ahead), and models without updatedAt (those need a provider
page). It cannot tell whether the status matches the provider's own lifecycle page: that is the audit.
Exit 0 always; it only reports.
"""
import argparse
import json
import re
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from html import unescape
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "scripts"))
import _lib as L  # noqa: E402


def cmd_due(args) -> int:
    today = date.fromisoformat(args.today) if args.today else date.today()
    buckets: dict[str, list[str]] = {k: [] for k in (
        "eos_past_end_of_service", "ga_past_end_of_service", "no_status", "eos_eol_missing_dates",
        "ga_with_deprecationDate", "eos_deprecationDate_ahead", "eol_endOfService_ahead", "missing_updatedAt")}
    for m in L.load_models():
        end = m.spec.get("endOfService")
        past = isinstance(end, str) and date.fromisoformat(end) <= today
        if m.status is None:
            buckets["no_status"].append(m.name)
        if m.status == "eos" and past:
            buckets["eos_past_end_of_service"].append(f"{m.name} (endOfService {end})")
        if m.status == "ga" and past:
            buckets["ga_past_end_of_service"].append(f"{m.name} (endOfService {end})")
        if m.status in ("eos", "eol") and not (m.spec.get("deprecationDate") or end):
            buckets["eos_eol_missing_dates"].append(f"{m.name} [{m.status}]")
        dep = m.spec.get("deprecationDate")
        if m.status == "ga" and dep:
            buckets["ga_with_deprecationDate"].append(f"{m.name} (deprecationDate {dep}): ga means not deprecated")
        if m.status == "eos" and isinstance(dep, str) and date.fromisoformat(dep) > today:
            buckets["eos_deprecationDate_ahead"].append(f"{m.name} (deprecationDate {dep}): not deprecated yet, should be ga")
        if m.status == "eol" and isinstance(end, str) and date.fromisoformat(end) > today:
            buckets["eol_endOfService_ahead"].append(f"{m.name} (endOfService {end}): not removed yet, or the provider extended it")
        if "updatedAt" not in m.spec:
            buckets["missing_updatedAt"].append(m.name)
    print(f"today: {today}")
    for key, items in buckets.items():
        print(f"\n{key}: {len(items)}")
        for item in items:
            print(f"  {item}")
    return 0


CARDS_INDEX = "https://docs.aws.amazon.com/bedrock/latest/userguide/model-cards.html"
CARD_BASE = "https://docs.aws.amazon.com/bedrock/latest/userguide/"
MONTHS = {m: i for i, m in enumerate(("jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"), 1)}
GEO = re.compile(r"^(global|us|eu|apac|in|jp|au|us-gov)\.")


def _get(url: str, retries: int = 3) -> str:
    for attempt in range(retries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "catalog-status/1"}), timeout=60) as r:
                return r.read().decode("utf-8", "replace")
        except Exception:
            if attempt == retries - 1:
                raise
    return ""


def _text(html: str) -> str:
    html = re.sub(r"(?is)<(script|style).*?</\1>", " ", html)
    html = re.sub(r"(?i)<br\s*/?>|</(p|div|li|tr|h\d|td|th|dt|dd)>", "\n", html)
    return re.sub(r"[ \t]+", " ", unescape(re.sub(r"<[^>]+>", " ", html)))


def _iso(value: str | None) -> str | None:
    """First `Month D, YYYY` date of a card value (a trailing GovCloud date in parentheses is ignored)."""
    m = re.match(r"\s*([A-Za-z]{3})[a-z]*\.? (\d{1,2})(?:st|nd|rd|th)?,? (\d{4})", value or "")
    return f"{m.group(3)}-{MONTHS[m.group(1).lower()]:02d}-{int(m.group(2)):02d}" if m and m.group(1).lower() in MONTHS else None


def parse_card(html: str) -> dict:
    text = _text(html)
    def field(key):
        m = re.search(rf"(?m)^\s*{key}:\s*(.*?)\s*$", text)
        return m.group(1) if m else None
    ids = {t for t in re.findall(r"(?m)^\s*([a-z0-9][a-z0-9._:-]+)\s*\|?\s*$", text) if "." in t and not t.startswith("http")}
    return {"lifecycle": field("Model lifecycle"), "legacy": field("Legacy date"), "eol": field("Model EOL date"), "ids": ids}


def expected(card: dict, today: date) -> str | None:
    lc = (card["lifecycle"] or "").lower()
    eol = _iso(card["eol"])
    if lc.startswith("eol") or (eol and date.fromisoformat(eol) <= today):
        return "eol"
    return "ga" if lc.startswith("active") else "eos" if lc.startswith("legacy") else None


def cmd_cards(args) -> int:
    today = date.fromisoformat(args.today) if args.today else date.today()
    cache = Path(args.dir)
    cache.mkdir(parents=True, exist_ok=True)
    try:
        index = _get(CARDS_INDEX)
    except Exception as err:
        print(f"cannot read the card index: {err}", file=sys.stderr)
        return 2
    names = sorted(set(re.findall(r"model-card-[a-z0-9.-]+\.html", index)))
    def load(name):
        path = cache / name
        if not path.exists() or args.refresh:
            path.write_text(_get(CARD_BASE + name))
        return name, parse_card(path.read_text())
    try:
        with ThreadPoolExecutor(8) as pool:
            cards = dict(pool.map(load, names))
    except Exception as err:
        print(f"cannot download the cards: {err}", file=sys.stderr)
        return 2
    by_id: dict[str, list[str]] = {}
    for name, c in cards.items():
        for i in c["ids"]:
            by_id.setdefault(i, []).append(name)
    patch, review, bad = [], [], 0
    for m in sorted(L.load_models(), key=lambda m: m.name):
        if m.prefix != "aws":
            continue
        ov = GEO.sub("", m.override or "")
        forms = {ov, re.sub(r"-v\d+:\d+$", "", ov)}
        forms |= {re.sub(r"-\d{8}$", "", f) for f in forms}  # snapshot-dated IDs: the card lists the family ID
        hits = sorted({n for f in forms for n in by_id.get(f, [])})
        if not hits:
            print(f"NO-CARD  {m.name} (overrideName {ov}); read the card by hand")
            continue
        if len(hits) > 1:
            print(f"AMBIGUOUS {m.name}: {', '.join(hits)}; read the card by hand")
            continue
        c = cards[hits[0]]
        exp = expected(c, today)
        if exp is None:
            print(f"UNKNOWN  {m.name}: card lifecycle {c['lifecycle']!r} ({hits[0]})")
            continue
        leg, eol = _iso(c["legacy"]), _iso(c["eol"])
        cat = (m.status, m.spec.get("deprecationDate"), m.spec.get("endOfService"))
        want = (exp, leg or cat[1], eol or cat[2])
        if cat == want:
            continue
        order = {"ga": 0, "eos": 1, "eol": 2}
        bad += 1
        line = f"MISMATCH {m.name}: catalog {cat[0]} {cat[1]} {cat[2]}  card {exp} legacy={c['legacy']!r} eol={c['eol']!r} ({hits[0]})"
        if order[exp] < order[m.status or "ga"]:
            review.append(line.replace("MISMATCH", "REVIEW  "))
            continue
        print(line)
        src = CARD_BASE + hits[0]
        if exp != m.status:
            patch.append({"target": m.name, "path": "labels.status", "value": exp, "source": src})
        for path, val, old in (("spec.deprecationDate", want[1], cat[1]), ("spec.endOfService", want[2], cat[2])):
            if val and val != old:
                patch.append({"target": m.name, "path": path, "value": val, "source": src})
    for line in review:
        print(line + "  (status would move backward: not patched)")
    print(f"{len(cards)} cards, {bad} mismatch(es)")
    if args.out:
        Path(args.out).write_text(json.dumps(patch, indent=1))
        print(f"patch with {len(patch)} entr(ies) written to {args.out}; review it, then scripts/audit.py apply")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("due")
    p.add_argument("--today")
    p.set_defaults(fn=cmd_due)
    p = sub.add_parser("cards")
    p.add_argument("--out")
    p.add_argument("--dir", default="/tmp/aws-cards", help="download cache (outside the repo)")
    p.add_argument("--today")
    p.add_argument("--refresh", action="store_true", help="download the cards again")
    p.set_defaults(fn=cmd_cards)
    p = sub.add_parser("date-ms")
    p.add_argument("date")
    p.set_defaults(fn=lambda a: print(L.date_to_ms(a.date)) or 0)
    args = ap.parse_args()
    return args.fn(args)


if __name__ == "__main__":
    sys.exit(main())
