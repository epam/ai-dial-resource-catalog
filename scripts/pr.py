#!/usr/bin/env python3
"""Open a pull request for a change in the working tree, the same way every time.

The mechanical half of `.agents/skills/_shared/open-pr.md`: preflight, branch, commit, push, PR body
and `gh pr create`. The agent decides *what* changed and writes the summary; this script decides
the branch name shape, validates the title, runs the checks and ticks the checklist from their real
results, pushes without a token in any URL and never merges, force-pushes or touches `development`.

  python scripts/pr.py check [--type T --slug S] [--allow-path P ...]
  python scripts/pr.py wait <number> [--timeout 420]       # exit 0 checks passed, 1 failed, 4 none reported
  python scripts/pr.py open --type feat|fix|docs|test|ci|chore --slug add-claude-5-6 \\
        --title "feat: add Claude 5.6" --summary-file summary.md [--issue N] [--draft] [--dry-run]

Environment (nothing is read from the repo):
  PR_REPO    owner/name that gets the branch and the PR (default: the `origin` remote). A fork works the
             same: the branch and the PR both live in PR_REPO, so test runs never touch the upstream.
  PR_BASE    base branch (default: development).
  GH_TOKEN   used by `gh` only (also for git over HTTPS through the gh credential helper).

Prerequisites: `gh`, the working tree edited but uncommitted, HEAD at the tip of PR_REPO's PR_BASE.

Exit codes: 0 done (or --dry-run ok), 1 a check failed (nothing pushed), 2 environment or input
problem (no token, clean tree, HEAD not at base, files outside the allowed paths, bad title),
3 the branch or an open PR for it already exists (nothing pushed), 4 `wait` saw no checks at all.
On success `open` prints one JSON object (url, number, branch, base, repo, checks, overlaps) last.
"""
import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TYPES = ("feat", "fix", "docs", "test", "ci", "chore")  # the PR title check (epam/ai-dial-ci) accepts these
TITLE_RE = re.compile(rf"^({'|'.join(TYPES)})(\([a-z0-9._-]+\))?!?: \S.*$")
SLUG_RE = re.compile(r"^[a-z0-9][a-z0-9-]{1,60}$")
DEFAULT_PATHS = ("catalog/", "examples/")
SECRET_RE = re.compile(
    r"github_pat_[A-Za-z0-9_]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|"
    r"-----BEGIN [A-Z ]*PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35}|sk-ant-[A-Za-z0-9_-]{20,}"
)
APACHE = ("By submitting this pull request, I confirm that my contribution is made under the terms "
          "of the Apache 2.0 license.")
TITLE_MAX = 100


class Stop(Exception):
    def __init__(self, code: int, message: str):
        super().__init__(message)
        self.code = code


def run(args: list[str], check: bool = True, env: dict | None = None) -> str:
    p = subprocess.run(args, cwd=ROOT, capture_output=True, text=True, env=env)
    if check and p.returncode:
        raise Stop(2, f"`{' '.join(args[:3])}` failed: {(p.stderr or p.stdout).strip()}")
    return p.stdout.strip() if p.returncode == 0 else ""


def git(*args: str, check: bool = True) -> str:
    return run(["git", *args], check=check)


def gh_json(*args: str):
    out = run(["gh", *args])
    return json.loads(out) if out else None


def repo_from_origin() -> str:
    url = git("remote", "get-url", "origin")
    m = re.search(r"github\.com[:/]([^/]+/[^/]+?)(?:\.git)?$", url)
    if not m:
        raise Stop(2, f"cannot read owner/name from the origin remote {url!r}; set PR_REPO")
    return m.group(1)


def settings() -> tuple[str, str]:
    repo = os.environ.get("PR_REPO") or repo_from_origin()
    if not re.fullmatch(r"[\w.-]+/[\w.-]+", repo):
        raise Stop(2, f"PR_REPO {repo!r} is not owner/name")
    return repo, os.environ.get("PR_BASE", "development")


def changed_files() -> list[str]:
    """Paths with changes (staged, unstaged, untracked); NUL-separated so names are never quoted or trimmed."""
    out = subprocess.run(["git", "status", "--porcelain", "-z", "--untracked-files=all"],
                         cwd=ROOT, capture_output=True, text=True, check=True).stdout
    parts, files = out.split("\0"), []
    i = 0
    while i < len(parts):
        entry = parts[i]
        if entry:
            files.append(entry[3:])
            if entry[0] in "RC":  # rename/copy: the next field is the old path
                i += 1
        i += 1
    return files


def preflight(repo: str, base: str, allow: tuple[str, ...], need_changes: bool = True) -> list[str]:
    """Return the changed files; raise Stop on any environment problem."""
    if not run(["which", "gh"], check=False):
        raise Stop(2, "`gh` not found; install it or run in the devcontainer")
    if subprocess.run(["gh", "auth", "status"], cwd=ROOT, capture_output=True).returncode:
        raise Stop(2, "gh is not authenticated: set GH_TOKEN (~/devcontainer.env) or run `gh auth login`")
    if not git("config", "user.email", check=False) or not git("config", "user.name", check=False):
        raise Stop(2, "git user.name / user.email are not set (GIT_USER_NAME / GIT_USER_EMAIL in the devcontainer)")
    # PR_REPO must be writable by this token; a read-only token fails here, not after the commit.
    perms = (gh_json("api", f"repos/{repo}") or {}).get("permissions") or {}
    if not perms.get("push"):
        raise Stop(2, f"the token cannot push to {repo}")
    tip = run(["gh", "api", f"repos/{repo}/branches/{base}", "--jq", ".commit.sha"])
    if not tip:
        raise Stop(2, f"{repo} has no branch {base}")
    if git("rev-parse", "HEAD") != tip:
        raise Stop(2, f"HEAD is not at the tip of {repo}@{base} ({tip[:7]}). Start from a clean checkout of it: "
                      f"git fetch <remote> {base} && git switch -C <work-branch> FETCH_HEAD, then redo the edits.")
    files = changed_files()
    if need_changes and not files:
        raise Stop(2, "the working tree has no changes")
    stray = [f for f in files if not f.startswith(allow)]
    if stray:
        raise Stop(2, "changes outside the allowed paths " + ", ".join(allow) + ": " + ", ".join(stray[:10])
                   + " (revert them, or pass --allow-path for a deliberate change)")
    return files


def overlaps(repo: str, files: list[str]) -> list[dict]:
    """Open PRs that touch any of the same files; they will conflict or duplicate this one."""
    mine, found = set(files), []
    for pr in gh_json("pr", "list", "--repo", repo, "--state", "open", "--limit", "100",
                      "--json", "number,title,url,files") or []:
        shared = sorted(mine & {f["path"] for f in pr.get("files", [])})
        if shared:
            found.append({"number": pr["number"], "title": pr["title"], "url": pr["url"], "files": shared[:5]})
    return found


def checks() -> dict:
    """The repo's own gates, as CI runs them."""
    res = {}
    for key, cmd in (("validate", ["python", "scripts/validate.py"]),
                     ("examples", ["python", "scripts/examples.py", "--check"])):
        p = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True)
        res[key] = {"ok": p.returncode == 0, "output": (p.stdout + p.stderr).strip()[-1500:]}
    return res


def secrets_in_diff() -> list[str]:
    hits = []
    for rel in changed_files():
        p = ROOT / rel
        if p.is_file():
            try:
                text = p.read_text(errors="ignore")
            except OSError:
                continue
            hits += [f"{rel}: {m.group(0)[:12]}..." for m in SECRET_RE.finditer(text)]
            token = os.environ.get("GH_TOKEN")
            if token and token in text:
                hits.append(f"{rel}: the value of GH_TOKEN")
    return hits


def build_body(summary: str, issue: str | None, results: dict, footer: str = "") -> str:
    box = lambda ok: "x" if ok else " "  # noqa: E731
    issues = f"- fixes #{issue}" if issue else "- none (no tracking issue)"
    return (
        f"### Applicable issues\n\n{issues}\n\n"
        f"### Description of changes\n\n{summary.strip()}\n\n"
        "### Checklist\n\n"
        f"- [{box(results['validate']['ok'])}] `python scripts/validate.py` passes\n"
        f"- [{box(results['examples']['ok'])}] `python scripts/examples.py` was run and `examples/` is committed\n"
        f"- [{box(results['secrets_ok'])}] No credentials, tokens or environment-specific hostnames were added\n\n"
        f"{APACHE}\n"
    ) + (f"\n{footer.strip()}\n" if footer else "")


def validate_inputs(args) -> tuple[str, str]:
    if args.type not in TYPES:
        raise Stop(2, f"--type must be one of {', '.join(TYPES)}")
    if not SLUG_RE.match(args.slug):
        raise Stop(2, f"--slug {args.slug!r}: lower-case letters, digits and - only (2-61 chars)")
    branch = f"{args.type}/{args.slug}"
    title = getattr(args, "title", None) or ""
    if title:
        if not TITLE_RE.match(title):
            raise Stop(2, f"title {title!r} must be `<type>(<scope>)?: <subject>` with a type of {', '.join(TYPES)}")
        if not title.startswith(args.type):
            raise Stop(2, f"title type and --type {args.type!r} differ")
        if len(title) > TITLE_MAX:
            raise Stop(2, f"title is longer than {TITLE_MAX} characters")
    return branch, title


def cmd_check(args) -> int:
    repo, base = settings()
    allow = DEFAULT_PATHS + tuple(args.allow_path or ())
    files = preflight(repo, base, allow, need_changes=False)
    print(f"repo {repo}  base {base}  head at base tip  changed files: {len(files)}")
    for ov in overlaps(repo, files) if files else []:
        print(f"OVERLAP #{ov['number']} {ov['title']} ({ov['url']}) shares {', '.join(ov['files'])}")
    if args.type and args.slug:
        branch, _ = validate_inputs(args)
        if branch_exists(repo, branch):
            print(f"branch {branch}: EXISTS in {repo}")
            return 3
        print(f"branch {branch}: free")
    return 0


def branch_exists(repo: str, branch: str) -> bool:
    p = subprocess.run(["gh", "api", f"repos/{repo}/git/ref/heads/{branch}"], cwd=ROOT, capture_output=True, text=True)
    return p.returncode == 0


def cmd_open(args) -> int:
    repo, base = settings()
    branch, title = validate_inputs(args)
    if not title:
        raise Stop(2, "--title is required")
    summary = Path(args.summary_file).read_text() if args.summary_file else ""
    if len(summary.strip()) < 40:
        raise Stop(2, "--summary-file is required and must say what changed and which official pages were used")
    if "<!--" in summary or "TODO" in summary:
        raise Stop(2, "the summary still holds a template comment or TODO")
    allow = DEFAULT_PATHS + tuple(args.allow_path or ())
    files = preflight(repo, base, allow)
    tip = git("rev-parse", "HEAD")  # preflight proved this is the base tip
    if branch_exists(repo, branch):
        open_prs = gh_json("pr", "list", "--repo", repo, "--head", branch, "--state", "open", "--json", "url") or []
        raise Stop(3, f"branch {branch} already exists in {repo}" + (f" with the open PR {open_prs[0]['url']}" if open_prs else "")
                   + "; choose another --slug (a date or a counter) or finish that PR")
    res = checks()
    leaks = secrets_in_diff()
    res["secrets_ok"] = not leaks
    failed = [k for k in ("validate", "examples") if not res[k]["ok"]]
    if leaks or failed:
        for k in failed:
            print(f"CHECK FAILED: {k}\n{res[k]['output']}", file=sys.stderr)
        if "examples" in failed:
            print("fix: python scripts/examples.py, then run this again", file=sys.stderr)
        for leak in leaks:
            print(f"SECRET-LIKE VALUE: {leak}", file=sys.stderr)
        raise Stop(1, "checks failed; nothing was committed or pushed")
    ov = overlaps(repo, files)
    summary_full = summary.strip()
    if ov:
        summary_full += "\n\n> Overlaps open PRs: " + ", ".join(f"#{o['number']}" for o in ov) + " (same files); merge order matters."
    body = build_body(summary_full, args.issue, res, args.body_footer or "")
    result = {"repo": repo, "base": base, "branch": branch, "title": title, "files": len(files),
              "checks": {k: res[k]["ok"] for k in ("validate", "examples")} | {"secrets": res["secrets_ok"]},
              "overlaps": ov}
    if args.dry_run:
        print(f"[dry run] branch {branch} -> {repo}:{base}\ntitle: {title}\nfiles: {len(files)}\n\n{body}")
        print(json.dumps(result | {"dry_run": True}))
        return 0
    git("switch", "-c", branch)
    git("add", "-A", "--", *allow)
    message = title + "\n\n" + summary.strip().split("\n\n")[0][:600]
    if args.trailer:
        message += "\n\n" + "\n".join(args.trailer)
    git("commit", "-q", "-m", message)
    askpass = {**os.environ, "GIT_TERMINAL_PROMPT": "0"}
    p = subprocess.run(["git", "-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential",
                        "push", f"https://github.com/{repo}.git", f"HEAD:refs/heads/{branch}"],
                       cwd=ROOT, capture_output=True, text=True, env=askpass)
    if p.returncode:
        raise Stop(2, f"push failed (the commit stays on the local branch {branch}): {p.stderr.strip()[-400:]}")
    cmd = ["gh", "pr", "create", "--repo", repo, "--base", base, "--head", branch, "--title", title, "--body", body]
    if args.draft:
        cmd.append("--draft")
    url = run(cmd).splitlines()[-1]
    result |= {"url": url, "number": int(url.rstrip("/").split("/")[-1])}
    # leave the tree clean at the base tip (detached), ready for the next PR of the same run
    git("switch", "--detach", tip, check=False)
    print(json.dumps(result))
    return 0


def cmd_wait(args) -> int:
    """Poll the PR's checks. Exit 0 all passed, 1 one failed, 4 none ever appeared (Actions off, wrong token scope)."""
    import time
    repo, _ = settings()
    deadline, seen = time.time() + args.timeout, False
    while True:
        p = subprocess.run(["gh", "pr", "checks", str(args.number), "--repo", repo, "--json", "name,bucket"],
                           cwd=ROOT, capture_output=True, text=True)
        rows = json.loads(p.stdout) if p.stdout.strip().startswith("[") else []
        if rows:
            seen = True
            buckets = {r["bucket"] for r in rows}
            if buckets - {"pending"}  == buckets:  # nothing pending
                bad = [r["name"] for r in rows if r["bucket"] in ("fail", "cancel")]
                print(json.dumps({"checks": {r["name"]: r["bucket"] for r in rows}, "ok": not bad}))
                return 1 if bad else 0
        if time.time() > deadline:
            print(json.dumps({"checks": {r["name"]: r["bucket"] for r in rows}, "ok": None,
                              "note": "checks still pending" if seen else "no checks were reported; Actions may be disabled on " + repo}))
            return 1 if seen else 4
        time.sleep(15)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    for name in ("check", "open"):
        p = sub.add_parser(name)
        p.add_argument("--type", help=f"one of {', '.join(TYPES)}")
        p.add_argument("--slug", help="branch suffix; the branch is <type>/<slug>")
        p.add_argument("--allow-path", action="append", help="extra path prefix allowed to change (default catalog/ examples/)")
    op = sub.choices["open"]
    op.add_argument("--title", help="PR title and commit subject: `<type>(<scope>)?: <subject>`")
    op.add_argument("--summary-file", help="markdown for 'Description of changes'")
    op.add_argument("--issue", help="issue number for 'fixes #N'; omit when there is none")
    op.add_argument("--draft", action="store_true")
    op.add_argument("--dry-run", action="store_true", help="run every check and print the PR; push nothing")
    op.add_argument("--body-footer", help="last line of the PR body, e.g. the harness attribution line")
    op.add_argument("--trailer", action="append", help="commit trailer line, e.g. 'Co-Authored-By: Name <mail>'")
    wp = sub.add_parser("wait", help="wait for the checks of a PR (exit 0 pass, 1 fail, 4 none reported)")
    wp.add_argument("number", type=int)
    wp.add_argument("--timeout", type=int, default=420, help="seconds (default 420)")
    args = ap.parse_args()
    try:
        return {"check": cmd_check, "open": cmd_open, "wait": cmd_wait}[args.cmd](args)
    except Stop as e:
        print(f"error: {e}", file=sys.stderr)
        return e.code


if __name__ == "__main__":
    sys.exit(main())
