# Open a pull request

The last step of every skill that changes `catalog/`. `python scripts/pr.py` does the mechanical part (checks, branch, commit, push, PR); the agent writes the summary. One run, one scenario, one PR.

## When

- **Interactive** (a person is in the session): open a PR only when asked ("make a PR"). Otherwise stop after the skill's report, as before.
- **Unattended** (cron, robot, a prompt that says so): always open the PR, never ask a question. Anything a skill says to "ask" or "confirm" becomes: leave that item unchanged, list it in the report under *needs a decision*, continue with the rest. A run with no change opens no PR and prints `nothing to change`.

## Setup

| What | Value |
| --- | --- |
| `gh` | in the devcontainer image; on a host install it. Authenticates from `GH_TOKEN` (`~/devcontainer.env`). |
| Token | fine-grained PAT on `PR_REPO`: Contents RW, Pull requests RW, Metadata R (Issues RW only for `compat-issue.md`). Never print it, never put it in a URL, a file or the report. |
| `PR_REPO` | `owner/name` that receives the branch **and** the PR. Default: the `origin` remote (`epam/ai-dial-resource-catalog`). Test runs use a fork, so the upstream stays clean. |
| `PR_BASE` | default `development`. |
| Git identity | `GIT_USER_NAME`, `GIT_USER_EMAIL` (devcontainer) or the host's git config. |

Start every run from `PR_BASE`'s tip: `git fetch https://github.com/$PR_REPO.git $PR_BASE && git switch -C work FETCH_HEAD`. `pr.py` refuses any other HEAD, so a PR never carries unrelated commits.

## Naming

Branch `<type>/<slug>`, title `<type>: <subject>` (optionally `<type>(<scope>): ...`), same `<type>`. Types are the ones the PR title check accepts: `feat`, `fix`, `docs`, `test`, `ci`, `chore`. Subject: imperative, lower case after the colon, at most 100 characters, no trailing period.

| Scenario | Type | Title | Branch slug |
| --- | --- | --- | --- |
| New model or variant | `feat` | `feat: add <Display Name> on <AWS\|Azure\|GCP>` (several: `add Claude Sonnet 5.6 and Claude Opus 5.6`) | `add-<model-id>` |
| Fix or edit one model (upstream, interfaces, features, description) | `fix` (`feat` when it adds a capability) | `fix: <what> for <name>` | `<name>-<what>` |
| `update-model-status` | `fix` | `fix: update status of <n> <provider> models` | `status-<provider>-<YYYY-MM-DD>` |
| `update-model-pricing` / `-limits` / `-naming` | `fix` | `fix: update <pricing\|limits\|names> of <n> <provider> models` | `<field>-<provider>-<YYYY-MM-DD>` |
| `update-model-compat` | `chore` | `chore: drop compatible_model_id for <n> models` | `compat-<YYYY-MM-DD>` |
| Skills, docs | `docs` | `docs: ...` | free |

One PR per scenario and provider: a status audit that touches AWS and Azure is two PRs, so each is reviewed against one provider's pages. A branch name that already exists is never reused: add the date or a counter. `pr.py` exits 3 and pushes nothing.

## Steps

1. Do the skill's work in the working tree. Run `python scripts/examples.py` after any `catalog/` change.
2. Write the summary file (scratchpad, never the repo). It is the skill's report and becomes *Description of changes*:
   - what changed, old to new, one row per model, each with the official page it came from;
   - verified unchanged, unverified, anomalies, *needs a decision*;
   - the date the pages were read; for compat also the adapter release tag.
   Do not paste the PR template, HTML comments or `TODO`; `pr.py` rejects them.
3. `python scripts/pr.py check --type <t> --slug <s>`: environment, paths, branch name, open PRs touching the same files (`OVERLAP`).
4. `python scripts/pr.py open --type <t> --slug <s> --title "<title>" --summary-file <file> --dry-run`, read the printed PR, then run it again without `--dry-run` (add `--draft` when the report has *needs a decision* items; `--issue N` when a tracking issue exists; `--trailer "Co-Authored-By: ..."` as the harness requires).
5. It prints one JSON line with `url`, `number`, `checks`, `overlaps`. Wait for CI: `gh pr checks <number> --repo $PR_REPO --watch`. A failure is a defect of the run: fix on the same branch with a new commit (`git push` through `scripts/pr.py` is not needed for follow-ups: `git -c credential.helper='!gh auth git-credential' push https://github.com/$PR_REPO.git HEAD:<branch>`), never force.
6. Report the URL, the checks and every open item. Do not merge, approve or close anything.

## What `pr.py` checks

`gh` and the token work and can push to `PR_REPO`; git identity; HEAD equals `PR_BASE`'s tip; every changed file is under `catalog/` or `examples/` (`--allow-path` for deliberate extras such as `docs/`); title shape and type; summary present; `validate.py` and `examples.py --check` pass; no token-like value in the changed files. It ticks the PR checklist from those real results. Exit codes: 0 done, 1 a check failed, 2 environment or input, 3 branch or PR already exists.

## Never

Merge, enable auto-merge, approve, force-push, push to `PR_BASE`, close or edit someone else's PR or issue, rewrite published history, `--no-verify`, change `.github/`. If the CI of the PR fails for a reason outside the change, say so in the report and leave the PR open.

## Known limits

- A fork has no `ACTIONS_BOT_TOKEN`, so the PR-title check fails there; `pr.py` validates the same rule locally.
- Issues are disabled on a fork, so the `compat-issue.md` flow cannot be run end to end there.
