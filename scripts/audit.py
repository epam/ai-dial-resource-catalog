#!/usr/bin/env python3
"""Audit helper for the update-model-* skills: `list` prints current values, `apply` writes a patch.

  python scripts/audit.py list --field limits|pricing|status|naming|compat [--prefix aws] [--skip-eol]
  python scripts/audit.py apply patch.json [--write]
  python scripts/audit.py scaffold --from <sibling> --name <new> [--override ID] [--display-name N] [--display-version V]

`list` groups files by prefix and by variant group (shared overrideName), with the provider file to
read for sources. `apply` takes a JSON list of
  {"target": "<overrideName or file name>", "path": "spec.limits.maxPromptTokens", "value": 200000, "source": "<url>"}
and edits only those lines, in every member of the variant group and the DIAL twin (see
.agents/skills/_shared/audit-loop.md). Paths: spec.limits.{maxPromptTokens,maxCompletionTokens,maxTotalTokens}
(int); spec.pricing.{prompt,completion,cacheRead,cacheWrite} (USD per 1M tokens, or {test, ifTrue, ifFalse}
with per-1M branches; written as per-token strings); labels.status (forward only; an entry with
"revert": true and a "source" may move it back when the provider itself reverted or extended its lifecycle); spec.deprecationDate,
spec.endOfService ("YYYY-MM-DD"); spec.updatedAt ("YYYY-MM-DD" or epoch ms); spec.displayName (group);
spec.displayVersion (target is a file name; its DIAL twin follows). null deletes a date or displayVersion.
Group-wide paths reach every file sharing the overrideName and the DIAL twin. A dry run by default: --write applies, then runs
scripts/validate.py and restores the files if it fails.

Exit codes: 0 done, 1 problems found (nothing written), 2 unsupported or unreadable input (do it by hand).
"""
import argparse
import json
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import _lib as L  # noqa: E402

FIELDS = ("limits", "pricing", "status", "naming", "compat")
PRICE_KEYS = ("prompt", "completion", "cacheRead", "cacheWrite")
# Paths that apply to the whole variant group; `spec.displayVersion` is per file (variants differ in it).
GROUP_WIDE = ("spec.limits.", "spec.pricing.", "labels.status", "spec.deprecationDate", "spec.endOfService", "spec.updatedAt", "spec.displayName")
DELETABLE = ("spec.deprecationDate", "spec.endOfService", "spec.updatedAt", "spec.displayVersion")


# --- list ---------------------------------------------------------------------------------------

def field_value(m: L.Model, fld: str) -> str:
    s = m.spec
    if fld == "limits":
        return " ".join(f"{k}={v}" for k, v in (s.get("limits") or {}).items()) or "-"
    if fld == "pricing":
        p = s.get("pricing") or {}
        unit = p.get("unit")
        body = " ".join(f"{k}={L.price_summary(p[k])}" for k in PRICE_KEYS if k in p)
        return (body or "-") + ("" if unit == "token" else f" (unit={unit}, not USD per 1M tokens)")
    if fld == "status":
        ms = s.get("updatedAt")
        parts = [f"status={m.status}", f"deprecationDate={s.get('deprecationDate', '-')}", f"endOfService={s.get('endOfService', '-')}",
                 f"updatedAt={L.ms_to_date(ms) if isinstance(ms, int) else '-'}"]
        return " ".join(parts)
    if fld == "naming":
        return f"{s.get('displayName')} | {s.get('displayVersion', '-')}"
    if fld == "compat":
        tracked = re.search(r"# tracked: (\S+)", m.text())
        cid = m.labels.get("compatible_model_id")
        return f"status={m.status} compat={cid if cid else '-'} {tracked.group(1) if tracked else ''}".rstrip()
    raise ValueError(fld)


def cmd_list(args) -> int:
    models = L.load_models()
    errors: list[str] = []
    providers = L.load_providers(errors)
    twins = L.twin_map(models)
    rows: dict[tuple, list[str]] = {}
    for m in models:
        if args.prefix and m.prefix != args.prefix:
            continue
        if args.skip_eol and m.status == "eol":
            continue
        if args.field == "compat" and "compatible_model_id" not in m.labels:
            continue
        # naming is per file; other fields group variants that share overrideName and value
        key = (m.prefix, m.name if args.field == "naming" else m.override, field_value(m, args.field))
        rows.setdefault(key, []).append(m.name)
    if args.format == "json":
        print(json.dumps([{"prefix": k[0], "overrideName": k[1], "value": k[2], "files": v} for k, v in sorted(rows.items(), key=lambda kv: (kv[0][0], str(kv[0][1])))], indent=1))
        return 0
    last = None
    for (prefix, override, value), names in sorted(rows.items(), key=lambda kv: (kv[0][0], str(kv[0][1]), kv[0][2])):
        if prefix != last:
            meta = providers.get(prefix)
            where = f".agents/skills/_providers/{prefix}.md" if meta else "NO PROVIDER FILE"
            extra = f", adapterRepo {meta['adapterRepo']}" if meta and args.field == "compat" else ""
            print(f"\n## {prefix}  (read {where}{extra})")
            last = prefix
        note = ""
        if prefix == "dial":
            note = "  [twin of " + ", ".join(sorted({twins[n] for n in names if n in twins})) + "]" if any(n in twins for n in names) else "  [no azure twin matched: unverified]"
        files = ", ".join(n.removeprefix(prefix + ".") for n in names)
        print(f"{files} | {override} | {value}{note}")
    return 0


# --- apply --------------------------------------------------------------------------------------

def scoped_models(models, twins, target: str, path: str) -> list[L.Model]:
    by_name = {m.name: m for m in models}
    if target in by_name:
        seed = [by_name[target]]
    else:
        seed = [m for m in models if m.override == target]
        if not seed:  # the first column of `list` shows file names without the provider prefix
            short = [m for m in models if m.name.split(".", 1)[-1] == target]
            if len(short) > 1:
                raise L.Unsupported(f"target {target!r} is ambiguous ({', '.join(sorted(m.name for m in short))}); use the full file name")
            seed = short
    if not seed:
        raise L.Unsupported(f"target {target!r} matches no file name or overrideName")
    if path == "spec.displayVersion":
        # per file: the named file and its twin only
        if target not in by_name:
            raise L.Unsupported("spec.displayVersion needs a file name as target (variants differ in it)")
        members = {target}
        members |= {d for d, a in twins.items() if a == target}
        if target in twins:
            members.add(twins[target])
        return [by_name[n] for n in sorted(members)]
    if not path.startswith(GROUP_WIDE):
        raise L.Unsupported(f"path {path!r} is not supported by apply; edit it by hand")
    names = {m.name for m in seed}
    for comp in L.components(models):
        if names & {m.name for m in comp}:
            names |= {m.name for m in comp}
    return [by_name[n] for n in sorted(names)]


def edit_one(m: L.Model, path: str, value, revert: bool = False) -> None:
    parts = path.split(".")
    if path.startswith("spec.pricing."):
        field_name = parts[2]
        if len(parts) != 3 or field_name not in PRICE_KEYS:
            raise L.Unsupported(f"unsupported pricing path {path}")
        if (m.spec.get("pricing") or {}).get("unit") != "token":
            raise L.Unsupported(f"{m.name}: pricing unit is not token; edit by hand")
        if isinstance(value, dict):
            if set(value) != {"test", "ifTrue", "ifFalse"}:
                raise L.Unsupported("conditional price value must be {test, ifTrue, ifFalse} (branches USD per 1M)")
            rendered = {"test": value["test"], "ifTrue": L.per1m_to_token(value["ifTrue"]), "ifFalse": L.per1m_to_token(value["ifFalse"])}
        else:
            rendered = L.per1m_to_token(value)
        block = L.render_price(field_name, rendered, 4)
        if not L.replace_block(m.lines, parts, block):
            rng = L.find_key(m.lines, ["spec", "pricing"])
            if rng is None:
                raise L.Unsupported(f"{m.name}: no pricing block")
            m.lines[rng[1]:rng[1]] = block  # new price key at the end of the block
        return
    if value is None:
        if path not in DELETABLE:
            raise L.Unsupported(f"{path} cannot be deleted by apply")
        L.delete_key(m.lines, parts)
        return
    if path == "labels.status":
        if value not in L.STATUS_ORDER:
            raise L.Unsupported(f"status must be one of {L.STATUS_ORDER}")
        old = m.status
        if old in L.STATUS_ORDER and L.STATUS_ORDER.index(value) < L.STATUS_ORDER.index(old) and not revert:
            raise L.Unsupported(f"{m.name}: status only moves forward ({old} -> {value} refused; "
                                'a provider that reverted its notice needs "revert": true and a "source" in the entry)')
        rendered = value
    elif path in ("spec.deprecationDate", "spec.endOfService"):
        date.fromisoformat(str(value))
        rendered = f'"{value}"'
    elif path == "spec.updatedAt":
        rendered = str(value if isinstance(value, int) else L.date_to_ms(str(value)))
    elif path.startswith("spec.limits."):
        if not isinstance(value, int) or isinstance(value, bool) or value <= 0 or parts[2] not in ("maxPromptTokens", "maxCompletionTokens", "maxTotalTokens"):
            raise L.Unsupported(f"{path} needs a positive integer")
        rendered = str(value)
    elif path in ("spec.displayName", "spec.displayVersion"):
        rendered = L.render_scalar(value)
    else:
        raise L.Unsupported(f"path {path!r} is not supported by apply; edit it by hand")
    if L.set_scalar(m.lines, parts, rendered):
        return
    if path in ("spec.deprecationDate", "spec.endOfService", "spec.updatedAt", "spec.displayVersion"):
        L.insert_key(m.lines, "spec", parts[1], [f"  {parts[1]}: {rendered}\n"])
    elif path == "spec.limits.maxCompletionTokens" or path.startswith("spec.limits."):
        raise L.Unsupported(f"{m.name}: {path} is not in the file (key shape differs); edit by hand")
    else:
        raise L.Unsupported(f"{m.name}: {path} missing in the file; edit by hand")


def cmd_apply(args) -> int:
    try:
        patch = json.load(sys.stdin if args.patch == "-" else open(args.patch))
        assert isinstance(patch, list) and all(isinstance(e, dict) and {"target", "path", "value"} <= set(e) for e in patch)
    except (OSError, ValueError, AssertionError) as err:
        print(f"patch unreadable: {err}; expected a JSON list of {{target, path, value, source}}", file=sys.stderr)
        return 2
    models = L.load_models()
    twins = L.twin_map(models)
    original = {m.name: list(m.lines) for m in models}
    report = []
    try:
        for e in patch:
            for m in scoped_models(models, twins, e["target"], e["path"]):
                before = list(m.lines)
                if e.get("revert") and not e.get("source"):
                    raise L.Unsupported(f'{m.name}: "revert": true needs a "source" (the provider page that reverted the status)')
                edit_one(m, e["path"], e["value"], revert=bool(e.get("revert")))
                m.reload()  # later entries see this edit; a bad edit fails here, before anything is written
                if before != m.lines:
                    report.append((m.name, e["path"], e["value"], e.get("source", "")))
    except (L.Unsupported, ValueError, KeyError) as err:
        print(f"unsupported, nothing written: {err}", file=sys.stderr)
        return 2
    changed = [m for m in models if m.lines != original[m.name]]
    for name, path, value, source in report:
        print(f"{name} | {path} -> {json.dumps(value)} | {source}")
    print(f"{len(changed)} file(s) change" + ("" if args.write else " (dry run; --write applies)"))
    if not args.write or not changed:
        return 0
    for m in changed:
        m.path.write_text(m.text())
    check = subprocess.run([sys.executable, str(L.ROOT / "scripts" / "validate.py")], capture_output=True, text=True)
    if check.returncode:
        for m in changed:
            m.path.write_text("".join(original[m.name]))
        print("validate.py failed, files restored:\n" + check.stderr + check.stdout, file=sys.stderr)
        return 1
    print(check.stdout.strip())
    return 0


TODO_KEYS = (("spec", "description"), ("spec", "limits"), ("spec", "pricing"))


def cmd_scaffold(args) -> int:
    """Copy the closest sibling to a new file: new name, path and (optionally) overrideName / display fields;
    dates and updatedAt are dropped; description, limits and pricing are marked `# TODO`, which validate.py rejects
    until the model's own official values replace them."""
    src = L.MODELS / f"{args.src}.yaml"
    dst = L.MODELS / f"{args.name}.yaml"
    if not src.exists() or dst.exists() or args.name.split(".", 1)[0] != args.src.split(".", 1)[0]:
        print("need an existing sibling with the same prefix and a new, unused name", file=sys.stderr)
        return 2
    lines = L.read_lines(src)
    try:
        L.set_scalar(lines, ["name"], args.name)
        L.set_scalar(lines, ["metadata", "path"], args.name)
        for flag, key in ((args.override, "overrideName"), (args.display_name, "displayName"), (args.display_version, "displayVersion")):
            if flag is not None and not L.set_scalar(lines, ["spec", key], L.render_scalar(flag)):
                if key == "displayVersion":
                    L.insert_key(lines, "spec", key, [f"  {key}: {L.render_scalar(flag)}\n"])
                else:
                    raise L.Unsupported(f"sibling has no spec.{key}")
        for key in ("deprecationDate", "endOfService", "updatedAt"):
            L.delete_key(lines, ["spec", key])
        L.set_scalar(lines, ["labels", "status"], "ga")
        for parent, key in TODO_KEYS:
            rng = L.find_key(lines, [parent, key])
            if rng is not None:
                lines[rng[0]] = lines[rng[0]].rstrip("\n") + "  # TODO: official value\n"
    except L.Unsupported as err:
        print(f"cannot scaffold: {err}", file=sys.stderr)
        return 2
    dst.write_text("".join(lines))
    print(f"created {dst.relative_to(L.ROOT)} from {args.src}; replace every `# TODO` with the model's own official value, "
          "set status, dates and updatedAt from official pages, then run scripts/validate.py (it fails while a TODO remains)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("list", help="current values per file, grouped by prefix and variant group")
    p.add_argument("--field", required=True, choices=FIELDS)
    p.add_argument("--prefix")
    p.add_argument("--skip-eol", action="store_true")
    p.add_argument("--format", choices=("text", "json"), default="text")
    p.set_defaults(fn=cmd_list)
    p = sub.add_parser("apply", help="apply a JSON patch (dry run unless --write)")
    p.add_argument("patch", help="patch file, or - for stdin")
    p.add_argument("--write", action="store_true")
    p.set_defaults(fn=cmd_apply)
    p = sub.add_parser("scaffold", help="copy a sibling into a new model file with TODO markers")
    p.add_argument("--from", dest="src", required=True)
    p.add_argument("--name", required=True)
    p.add_argument("--override")
    p.add_argument("--display-name")
    p.add_argument("--display-version")
    p.set_defaults(fn=cmd_scaffold)
    args = ap.parse_args()
    return args.fn(args)


if __name__ == "__main__":
    sys.exit(main())
