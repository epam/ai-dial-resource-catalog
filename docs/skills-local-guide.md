# Trying the model skills locally

How to run the model skills and `scripts/pr.py` on your machine against **your own fork**, before pointing anything at the upstream repository. Background and test results: [skills-readiness.md](skills-readiness.md). The PR procedure itself: `.agents/skills/_shared/open-pr.md`.

Rule of thumb: until you mean to change the upstream, keep `PR_REPO` on your fork. A fine-grained token scoped to the fork cannot write anywhere else, which is the point.

## 1. Set up (once)

| What | How |
| --- | --- |
| Python 3.14+ and the resolver | `python3.15 -m venv ~/.venvs/catalog && ~/.venvs/catalog/bin/pip install "git+https://github.com/epam/ai-dial-catalog-resolver.git@0.1.1" ruamel.yaml jsonschema` (the resolver version is `RESOLVER_REF` in `.devcontainer/Dockerfile`; a system Python 3.10 is too old) |
| `gh` | `brew install gh`, or the release binary matching `GH_VERSION` in `.devcontainer/Dockerfile` |
| A fork | Fork the repository on GitHub. Enable **Actions** in the fork's settings (workflows are off on a new fork), or no CI will run |
| Token | A fine-grained PAT limited to the fork: Contents RW, Pull requests RW, Metadata R (Issues RW only if you test `add-model/references/compat-issue.md`, and issues must be enabled on the fork) |
| Git identity | `git config user.name` / `user.email` |

Keep the token in `~/devcontainer.env` (see `.env.example`; the devcontainer reads the same file) and load it from a small env file, never from the repository:

```bash
# ~/catalog-env.sh
set -a; . ~/devcontainer.env; set +a
export PATH=$HOME/.venvs/catalog/bin:$PATH
export PR_REPO=<your-user>/ai-dial-resource-catalog   # receives the branch and the PR
export PR_BASE=development                            # base branch of that PR
```

`source ~/catalog-env.sh` in each shell. Never print, log or commit the token.

## 2. Checks that push nothing

```bash
python scripts/validate.py                       # conventions and schema
python scripts/examples.py --check               # committed examples are current
python scripts/pr.py check --type fix --slug demo        # token, push right, base, paths, free branch name
python .agents/skills/update-model-status/scripts/status.py due     # offline status contradictions
python .agents/skills/update-model-status/scripts/status.py cards   # AWS: every Bedrock card against the catalog (~10 s)
python .agents/skills/update-model-compat/scripts/compat.py audit   # compat report, dry run
python .agents/skills/update-model-pricing/scripts/price.py aws     # AWS prices against the price lists
```

`pr.py check` stops with "HEAD is not at the tip" unless HEAD equals the tip of `PR_REPO`'s `PR_BASE`; step 3 explains how to get there.

If you want skills edited in a branch of yours to be what the PRs are built on, push that branch to the fork's `PR_BASE` first (a fast-forward, no force):

```bash
git -c credential.helper= -c 'credential.helper=!gh auth git-credential' \
  push https://github.com/$PR_REPO.git HEAD:refs/heads/$PR_BASE
```

## 3. Run a scenario and open a PR

Start every run from the tip of the base, then edit:

```bash
git fetch https://github.com/$PR_REPO.git $PR_BASE && git switch --detach FETCH_HEAD
```

**With Claude Code** (what a robot would do): run `claude` in the repository and give the task the way a user or scheduler would. The words *unattended* and *open the PR* switch on the no-questions mode and the `pr.py` step:

- `Add <model> on <AWS|Azure|GCP> to the catalog, unattended, and open the PR`
- `Run the model status audit, unattended, and open the PR(s)`
- `Run the model compatibility check, unattended, apply and open the PR`
- `The description of <file> is wrong, fix it from the official source and open the PR`

**By hand** (to test `pr.py` alone): edit a file under `catalog/`, then

```bash
python scripts/examples.py
echo "What changed and which official page says so (40+ characters, no template comments)" > /tmp/summary.md
python scripts/pr.py open --type fix --slug my-test --title "fix: my test change" \
    --summary-file /tmp/summary.md --dry-run          # prints the whole PR, pushes nothing
python scripts/pr.py open --type fix --slug my-test --title "fix: my test change" \
    --summary-file /tmp/summary.md --body-footer "🤖 Generated with [Claude Code](https://claude.com/claude-code)"
python scripts/pr.py wait <number from the JSON>     # 0 passed, 1 failed, 4 no checks appeared
```

After `open` the checkout is back on the base tip, so the next PR (for example the next provider of an audit) starts with the same `git switch --detach FETCH_HEAD`.

## 4. What a good run looks like

- The PR body has the change table (old, new, official source), the checklist ticked, the footer last.
- Branch `<type>/<slug>`, title `<type>: <subject>` with a type of `feat|fix|docs|test|ci|chore`.
- The diff touches only `catalog/` and `examples/`; anything else makes `pr.py` exit 2.
- `CI` is green on the fork. `Validate PR title` ends in `startup_failure` there (it needs the upstream secret `ACTIONS_BOT_TOKEN`); `pr.py` checks the same rule locally.
- Running the same slug again exits 3 instead of opening a second PR.

| Exit | Meaning |
| --- | --- |
| 0 | done (or a dry run that passed) |
| 1 | a check failed: nothing committed or pushed (`wait`: a check failed) |
| 2 | environment or input: no token, clean tree, HEAD not at the base tip, files outside the allowed paths, bad title |
| 3 | the branch or an open PR for it exists |
| 4 | `wait` saw no checks (Actions off, or the token cannot see them) |

## 5. Making a test bench with a known right answer

To see whether a skill finds a problem, plant one on a branch of your fork and compare with the original:

1. Branch from your base, break something real: delete a model file (`add-model`), put a wrong `description` (`edit-model`), set an old `status` and drop the dates (`update-model-status`), restore a `compatible_model_id` label on a model the adapter lists (`update-model-compat`). Regenerate `examples/`, commit, push the branch to the fork.
2. Run the scenario with `PR_BASE=<that branch>`.
3. Diff the file in the PR against the original: `git diff origin/development -- catalog/models/<file>`. In the 2026-12-29 runs the add, status and compat files came back byte-identical.

Do not delete a bench branch while PRs based on it are open: GitHub closes them.

## 6. Before moving to the upstream

- Keep `PR_REPO` on the fork until the PR and the checks look right.
- The upstream needs its own token with write access there; the fork token cannot reach it. Who owns that token, the schedule and the review policy are open questions listed in [skills-readiness.md](skills-readiness.md).
- Not tried locally yet: running the same steps inside the devcontainer (`gh` is in the image, `GH_TOKEN` comes from `~/devcontainer.env`) and `apply-to-core`. Both need Docker running.
