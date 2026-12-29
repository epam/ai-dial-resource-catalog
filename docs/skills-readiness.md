# Model skills: readiness for automation

State of the model skills (`add-model`, `edit-model`, `update-model-*`) after the end-to-end runs of 2026-12-29: what was tested, what broke, what was fixed, what is still open. How to try everything yourself: [skills-local-guide.md](skills-local-guide.md). The PR procedure itself is in `.agents/skills/_shared/open-pr.md`; each skill's *Contract* section says what it takes, what it produces and how it behaves unattended.

## How it was tested

- **Bench.** A fork (`PR_REPO=romario999/ai-dial-resource-catalog`) with a branch `bench` that carries seeded drift, so every run has a known correct result. The upstream repository was not touched.
- **Runner.** One fresh agent per scenario, in its own worktree, told only the task a user or a scheduler would give and "unattended". It read the repository's skills and nothing else, opened the PR with `scripts/pr.py` and reported every ambiguity it met. It was not allowed to edit the skills.
- **Ground truth.** Each fixture came from a real file or a real bug, so the PR could be compared with the right answer.

| Scenario | Task given | Fixture | Result |
| --- | --- | --- | --- |
| add | "Add Google Gemma 4 E2B on AWS Bedrock" | the file `aws.google.gemma-4-e2b.yaml` deleted | PR opened; the file it wrote is **byte-identical** to the deleted one (every field re-derived from the card, the AWS price list and the sibling) |
| edit | "The description of `aws.nvidia.nemotron-nano-9b-v2` is wrong; fix it" | description replaced by a wrong one | PR opened (draft); description rebuilt from the Bedrock card; two other errors in the file (`modality`, `max_tokens`) reported, not fixed |
| status | "Run the status audit for the whole catalog" | `kimi-k3` and `azure.gpt-4o-transcribe` put back to their pre-fix state (the bug of the status ticket) | two PRs (AWS, Azure), GCP correctly produced none; both files **byte-identical** to the correct state; every item it could not verify was listed in the PR body |
| compat | "Run the compatibility check and apply" | the label and mapping put back on a model the adapter lists natively | PR opened; file **byte-identical** to the original; report mode counted 31 still-compat, 21 next-release, 0 broken |

After the fixes below, the PR tooling was run again from a single checkout for two providers in a row (AWS then Azure): both PRs opened, the tree returned to the base tip in between, an already used branch name exited 3, and `pr.py wait` exited 4 for "no checks".

## What broke, and what was done

| # | Found by | Problem | Fix |
| --- | --- | --- | --- |
| 1 | review | No skill opened a PR: every one ended with "do not commit unless asked"; no convention for branch, commit, title or body; past PR bodies were the unfilled template. | `scripts/pr.py` (`check`, `open`, `wait`) and `_shared/open-pr.md`: branch `<type>/<slug>`, title type check, body built from the template with the checklist ticked from real results, push without a token in the URL, never merge or force. |
| 2 | review | Skills ask questions ("confirm with the user", "ask before writing"); a robot cannot answer. | *Contract* section in every skill: input, output, unattended behaviour (leave the item unchanged, list it under *needs a decision*). |
| 3 | review | Nobody owned "edit an existing model" (only connection data was covered). | New skill `edit-model` with a field-ownership table; rule: fix only what was asked, report other errors. |
| 4 | build | `pr.py` lost the first character of a path from `git status`; `check` crashed on `--title`. | Fixed (`-z` parsing, `getattr`). |
| 5 | edit, add, status, compat | The PR body had no place for the harness attribution line. | `--body-footer`. |
| 6 | all four | On the fork no check ever appeared (workflows were disabled; enabling Actions fixed it), and `gh pr checks --watch` waits forever. | `pr.py wait`: exit 0 pass, 1 fail, 4 none reported; the doc says what a robot reports. |
| 7 | status | `pr.py` takes the whole tree, so an audit over three providers needs a loop; the tree stayed on the PR branch afterwards. | `open` returns the tree to the base tip (detached); loop written into `update-model-status`. |
| 8 | status | The AWS lifecycle needs all ~150 model cards; with WebFetch per model that is unrealistic, and the lifecycle page omits models. | `status.py cards`: downloads the cards (10 s), matches on `overrideName`, prints MISMATCH / REVIEW / NO-CARD, writes a patch. 0 false positives on the clean catalog; found the seeded drift. |
| 9 | edit | The card URL pattern in `_providers/aws.md` is wrong when the model ID starts with the vendor; a wrong URL fails silently. | Take the link from the card index. |
| 10 | compat | Report mode printed no `broken` or `next release` count; no per-provider run; no list of written files; "for 1 models". | `compat.py`: summary line with all counts, `--prefix`, `written:` line; title wording `model(s)`. |
| 11 | status | `audit.py apply` refused the short file name that `list` prints. | Accepted when unambiguous. |
| 12 | add | No script finds the AWS price of a model that is not in the catalog. | `price.py aws --model <overrideName>`. |
| 13 | add, status | Doc gaps: `userRoles` is a comment in all 189 files but a value in the docs; branch slug and title wording undefined (`add-google.gemma...`, "1 AWS models"); when to open a draft; multimodal input labels; unverified `max_tokens`; scaffold leaves capability / modality / features unmarked; dead or redirecting source URLs (`docs.x.ai`, `aistudio.google.com`, Gemma). | Fixed in `docs/model-format.md`, `fields.md`, `open-pr.md`, the provider files and `add-model`. |
| 14 | status | Azure Models API needs `az login`; a robot cannot re-read it. | Rule in `_providers/azure.md`: API-only values stay and are listed as unverified; recorded disagreements are kept as *needs a decision*. |

## Known limitations

- **CI on the bench.** Verified after Actions was enabled on the fork (2026-12-29): `CI` ran on all seven bench PRs and `validate` and `examples` passed on each, matching the local gate of `pr.py`. `Validate PR title` fails there with `startup_failure`: it calls a reusable workflow of `epam/ai-dial-ci` that requires the secret `ACTIONS_BOT_TOKEN`, which a fork does not have. That is a property of the fork, not of the PRs; `pr.py` checks the same title rule locally. A `startup_failure` creates no check run, so `pr.py wait` cannot see it and reports only the checks that exist.
- **Issues are disabled on the fork**, so the compat-issue step of `add-model` (preview, approval, `gh issue create`) was not run end to end. By design a robot never creates it: the PR carries the draft.
- **Not run in this round:** `update-model-pricing`, `-limits`, `-naming` (same audit loop and PR path, no seeded scenario), `apply-to-core` (needs the devcontainer's Core), `release-catalog` (interactive only).
- **Environment.** The runs used a host checkout with `gh` outside the image, not the devcontainer (Docker was not running). `pr.py` reads only `GH_TOKEN`, so it should behave the same in the image; that is not demonstrated.
- **One run per scenario, one model.** Run-to-run variance was not measured. The add result matching byte for byte is strong evidence for a well-documented AWS case, not a guarantee for Azure or GCP.
- **Azure and GCP lifecycles are read from pages by the agent** (markdown via `curl -H 'Accept: text/markdown'` works); only AWS has a script. About nine Azure `endOfService` values depend on the Models API and stay unverified without `az login`.
- **`updatedAt`** is missing on about 72 files (38 AWS, 18 Azure, 16 GCP at the time of the status run): the providers publish no cutoff, or only a pretraining one. Intentionally left unset.
- **Open ruling:** whether a mantle-only row in the adapter's *Supported models* table is native for a file that uses the legacy Bedrock runtime (see `update-model-compat`).
- **Open data conflicts** kept by rule: `azure.gpt-image-1.5` / `-2` retirement dates (schedule page against API), `azure.gpt-4.1*` (Deprecated on the page, Legacy in the API), `azure.sora-2`.
- **Same-repo branches only.** `pr.py` pushes the branch to `PR_REPO` itself; the upstream needs a token with write access, and fork-to-upstream PRs are not supported.
- **Draft rule is a judgment** (`--draft` only when the change is not safe to merge as it stands).
- Needs the network: provider pages, adapter READMEs, the AWS price list, `gh`. A scheduled job must provide it and `GH_TOKEN`.

## Ready for the automation ticket

Prerequisites that are done: a PR path with checks and consistent names, per-skill contracts, an unattended behaviour for every question, scripts for the mechanical halves of status (AWS), compat and pricing. What the next ticket still has to decide: where the token lives and its scope for the upstream, the schedule per skill, who reviews robot PRs (CODEOWNERS), the policy for stale robot PRs (an open PR on the same files is reported as `OVERLAP`, nothing closes it), and enabling CI where the robot runs.
