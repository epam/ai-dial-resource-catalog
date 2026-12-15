#!/usr/bin/env python3
"""Generate or check examples/terraform (.tf) and examples/core (DIAL Core JSON) with ai-dial-catalog-resolver.

    python scripts/examples.py           regenerate both folders (run before committing a catalog change)
    python scripts/examples.py --check   regenerate, compare with what is committed, restore, exit 1 on drift (CI)

The resolver never deletes files, so each folder is wiped first: models removed from catalog/ must not
linger. Standard library only.
"""
import argparse
import filecmp
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXAMPLES = ROOT / "examples"
TARGETS = (("terraform", "tf"), ("core", "json"))  # folder, resolver --format


def generate() -> None:
    for folder, fmt in TARGETS:
        out = EXAMPLES / folder
        shutil.rmtree(out, ignore_errors=True)
        env = {**os.environ, "OUT_DIR": str(out)}
        subprocess.run(["ai-dial-catalog-resolver", "-c", "resolve.yaml", "--format", fmt],
                       cwd=ROOT / "ci", env=env, check=True, stdout=subprocess.DEVNULL)


def diff(a: Path, b: Path) -> list[str]:
    """Paths (relative) that differ between two trees; empty when identical."""
    cmp = filecmp.dircmp(a, b)
    out = [f"only in committed: {p}" for p in cmp.left_only] + [f"only in generated: {p}" for p in cmp.right_only]
    out += [f"differs: {p}" for p in filecmp.cmpfiles(a, b, cmp.common_files, shallow=False)[1]]
    for sub in cmp.common_dirs:
        out += [f"{sub}/{p}" for p in diff(a / sub, b / sub)]
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--check", action="store_true", help="fail when examples/ differs from a fresh run; restore it")
    args = ap.parse_args()
    if not shutil.which("ai-dial-catalog-resolver"):
        print("ai-dial-catalog-resolver not on PATH (use the devcontainer)", file=sys.stderr)
        return 2
    if not args.check:
        generate()
        print("examples/ regenerated. Review with 'git status examples' and commit it together with catalog/.")
        return 0
    with tempfile.TemporaryDirectory() as tmp:
        snap = Path(tmp) / "examples"
        EXAMPLES.mkdir(exist_ok=True)
        shutil.copytree(EXAMPLES, snap)
        generate()
        changes = diff(snap, EXAMPLES)
        if changes:
            shutil.rmtree(EXAMPLES)
            shutil.copytree(snap, EXAMPLES)
    if not changes:
        print("examples/ is up to date.")
        return 0
    print("\n".join(changes[:40]))
    print("\nexamples/ is out of date with catalog/. Run 'python scripts/examples.py' and commit the result "
          "to this branch.", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
