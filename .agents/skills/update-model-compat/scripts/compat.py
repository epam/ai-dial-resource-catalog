#!/usr/bin/env python3
"""Compat audit for update-model-compat: which `compatible_model_id` models the adapter now lists natively.

  python .agents/skills/update-model-compat/scripts/compat.py audit [--write] [--prefix aws|gcp] [--ref TAG_OR_BRANCH]

Reads every file with `labels.compatible_model_id`, fetches the adapter README (`adapterRepo` of its provider
file) at its **latest release tag** (a model counts as native only once a release lists it; `--ref development`
shows what the next release will list, for a preview, and should not be used with --write) from
raw.githubusercontent.com, parses only the *Supported models* tables and classifies each
overrideName group: native (listed in a table: label and extraData mapping are removed), not native (kept;
a mapping whose value is no longer in a table is reported as broken) or unverified. Dry run by default;
--write removes the label, its `# tracked:` comment and extraData.compatible_model_id for native groups,
then runs scripts/validate.py and restores the files if it fails.

The summary line always has `native`, `still compat`, `broken` and `next release` counts; `next release` are
still-compat groups that the adapter's `development` README already lists (computed unless --ref is given).
--prefix limits the audit (and --write) to one provider, so each provider gets its own PR.

Exit codes: 0 done, 1 validate failed (restored), 2 a README could not be fetched or parsed (do it by hand,
per SKILL.md). Never closes or comments on issues; it prints the tracking URLs of the removed ones.
"""
import argparse
import json
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "scripts"))
import _lib as L  # noqa: E402

GEO = re.compile(r"^(global|us|eu|apac)\.")


def latest_release(repo: str) -> str:
    with urllib.request.urlopen(f"https://api.github.com/repos/{repo}/releases/latest", timeout=30) as r:
        return json.loads(r.read().decode())["tag_name"]


def fetch_readme(repo: str, ref: str) -> str:
    url = f"https://raw.githubusercontent.com/{repo}/{ref}/README.md"
    with urllib.request.urlopen(url, timeout=30) as r:
        return r.read().decode()


def expand(cell: str) -> set[str]:
    """`claude-opus-4-6[@default]` -> both spellings; backticks and escapes dropped."""
    cell = cell.strip().strip("`").replace("\\|", "|").strip()
    names = {cell}
    while any("[" in n for n in names):
        nxt = set()
        for n in names:
            m = re.search(r"\[([^\[\]]*)\]", n)
            if m:
                nxt |= {n[:m.start()] + n[m.end():], n[:m.start()] + m.group(1) + n[m.end():]}
            else:
                nxt.add(n)
        names = nxt
    return {n.strip("`").strip() for n in names if n.strip()}


def supported_names(readme: str) -> set[str]:
    """Deployment names from the tables of the `## Supported models` section only."""
    m = re.search(r"^## Supported models\s*$", readme, flags=re.M)
    if not m:
        raise ValueError("no '## Supported models' section")
    rest = readme[m.end():]
    end = re.search(r"^## ", rest, flags=re.M)
    section = rest[:end.start()] if end else rest
    names: set[str] = set()
    col = None
    for line in section.splitlines():
        if not line.startswith("|"):
            col = None
            continue
        cells = [c.strip() for c in re.split(r"(?<!\\)\|", line.strip().strip("|"))]
        if col is None:
            lowered = [c.lower() for c in cells]
            col = next((i for i, c in enumerate(lowered) if "deployment name" in c or c == "model id"), None)
            continue
        if set("".join(cells)) <= set("-: "):
            continue
        if col < len(cells):
            names |= expand(cells[col])
    if not names:
        raise ValueError("no deployment names parsed from the Supported models tables")
    return names


def remove_compat(m: L.Model) -> None:
    """Delete the label (with its `# tracked:` comment, on the same line) and `compatible_model_id` from every
    upstream's extraData; an extraData left empty drops its upstream, and no upstream left means `upstreams: []`."""
    lines = m.lines
    L.delete_key(lines, ["labels", "compatible_model_id"])
    ups = L.find_key(lines, ["spec", "upstreams"])
    if ups is None:
        return
    start, end = ups
    block = [ln for ln in lines[start + 1:end] if not re.match(r"^\s+compatible_model_id:", ln)]
    out: list[str] = []
    for i, ln in enumerate(block):
        if re.match(r"^\s+- extraData:\s*(\{\})?\s*$", ln):
            nxt = block[i + 1] if i + 1 < len(block) else ""
            if not nxt.strip() or re.match(r"^\s+- ", nxt):
                continue  # extraData is empty now: drop the upstream
        out.append(ln)
    if any(ln.strip() and not ln.strip().startswith("#") for ln in out):
        lines[start + 1:end] = out
    else:
        lines[start:end] = [lines[start].split(":")[0] + ": []\n"]


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["audit"])
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--prefix", help="audit only this provider prefix (aws, gcp)")
    ap.add_argument("--ref", help="tag or branch of the adapter repo; default: its latest release")
    args = ap.parse_args()
    errors: list[str] = []
    providers = L.load_providers(errors)
    models = [m for m in L.load_models() if "compatible_model_id" in m.labels and (not args.prefix or m.prefix == args.prefix)]
    original = {m.name: list(m.lines) for m in models}
    tables: dict[str, set[str]] = {}
    upcoming: dict[str, set[str] | None] = {}
    refs: dict[str, str] = {}
    for prefix in sorted({m.prefix for m in models}):
        repo = (providers.get(prefix) or {}).get("adapterRepo")
        if not repo or repo == "none":
            print(f"{prefix}: no adapterRepo; cannot audit", file=sys.stderr)
            return 2
        try:
            refs[prefix] = args.ref or latest_release(repo)
            tables[prefix] = supported_names(fetch_readme(repo, refs[prefix]))
            try:  # the next release: what `development` lists beyond the latest tag
                upcoming[prefix] = None if args.ref else supported_names(fetch_readme(repo, "development"))
            except Exception:
                upcoming[prefix] = None
        except Exception as err:  # network or README shape changed: the agent takes over
            print(f"{prefix}: cannot read the {repo} README ({args.ref or 'latest release'}): {err}", file=sys.stderr)
            return 2
    groups: dict[tuple, list[L.Model]] = {}
    for m in models:
        groups.setdefault((m.prefix, m.override), []).append(m)
    native, kept, broken, next_release = [], [], [], []
    for (prefix, override), members in sorted(groups.items()):
        bare = GEO.sub("", override or "")
        label = members[0].labels["compatible_model_id"]
        if bare in tables[prefix]:
            native.append((prefix, override, members))
        else:
            kept.append((override, label))
            if upcoming.get(prefix) is not None and bare in upcoming[prefix]:
                next_release.append(override)
            if label not in tables[prefix]:
                broken.append((override, label))
    tracked = {}
    for prefix, override, members in native:
        for m in members:
            remove_compat(m)
            m.reload()
            hit = re.search(r"# tracked: (\S+)", "".join(original[m.name]))
            tracked.setdefault(hit.group(1) if hit else "(none)", []).append(m.name)
    nxt = "unknown" if any(v is None for v in upcoming.values()) else str(len(next_release))
    print(f"README ref {refs}; native: {len(native)} group(s), still compat: {len(kept)}, broken: {len(broken)}, next release: {nxt}")
    for prefix, override, members in native:
        print(f"  remove: {override}  [{', '.join(m.name for m in members)}]  (listed in the {prefix} adapter Supported models table)")
    for override, label in kept:
        print(f"  keep:   {override} -> {label}")
    for override in next_release:
        print(f"  next release: {override} (listed on development, not in a release yet; keep the mapping)")
    for override, label in broken:
        print(f"  BROKEN mapping (value no longer in the table): {override} -> {label}")
    if tracked:
        print("tracking issues of the removed models (list them in the report for a person; never close or comment from a robot):")
        for url, names in tracked.items():
            print(f"  {url}: {len(names)} file(s)")
    changed = [m for m in models if m.lines != original[m.name]]
    if args.write and args.ref:
        print(f"refusing --write with --ref {args.ref!r}: only the latest release counts as native (--ref is a preview)", file=sys.stderr)
        return 2
    if not args.write or not changed:
        print(f"{len(changed)} file(s) change" + ("" if args.write else " (dry run; --write applies)"))
        return 0
    for m in changed:
        m.path.write_text(m.text())
    check = subprocess.run([sys.executable, str(L.ROOT / "scripts" / "validate.py")], capture_output=True, text=True)
    if check.returncode:
        for m in changed:
            m.path.write_text("".join(original[m.name]))
        print("validate.py failed, files restored:\n" + check.stderr + check.stdout, file=sys.stderr)
        return 1
    print("written: " + ", ".join(m.name for m in changed))
    print(check.stdout.strip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
