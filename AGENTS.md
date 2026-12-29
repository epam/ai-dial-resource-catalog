# AGENTS.md

Guidance for AI coding agents working in this repository. Humans: see [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

## Purpose

Source-of-truth catalog of DIAL resource definitions (YAML): models, applications, toolsets and application type schemas. It deploys nothing.
Consumer repos point `ai-dial-catalog-resolver` (0.1+) at it by git ref (`catalog.location`, `ref`, `path: catalog/`) and layer their own
overrides on top. Output is Terraform or DIAL Core JSON. Default branch: `development`.

## Documentation

Read these instead of re-deriving them; they are not repeated here.

| Page | Read it for |
| --- | --- |
| [docs/model-format.md](docs/model-format.md) | **Model file conventions**: key order, naming and platform/adapter pairing, labels, dates, limits, pricing, upstreams, interfaces. Read before editing any model. |
| [docs/resource-kinds.md](docs/resource-kinds.md) | Application, ToolSet and ApplicationTypeSchema documents; placeholder rules |
| [docs/architecture.md](docs/architecture.md) | How the resolver reads the catalog, layering, ownership |
| [docs/validation.md](docs/validation.md) | What `scripts/validate.py` and CI check |
| [docs/development.md](docs/development.md) | Dev container, commands, examples, CI, releasing |
| [docs/skills-readiness.md](docs/skills-readiness.md) | What the model skills were tested on, what broke, known limits of unattended runs |
| [docs/skills-local-guide.md](docs/skills-local-guide.md) | Run the model skills and `scripts/pr.py` locally against a fork before using the upstream |

## Layout

| Path | What |
| --- | --- |
| `catalog/` | Resource root; the only folder the resolver reads. Every non-hidden yaml/yml under it is a resource, so keep tooling YAML outside it. `models/` (`aws.*`, `azure.*`, `gcp.*`, `dial.*`), `application/`, `toolsets/`, `applicationtypeschemas/`. |
| `scripts/` | `validate.py` (checks), `examples.py` (generate/check `examples/`), `audit.py` (`list` / `apply` / `scaffold`, used by the skills), `pr.py` (`check` / `open`: branch, commit, push, PR), `_lib.py` (shared loader and line editor). |
| `ci/` | Resolver configs: `resolve.yaml` (output dir from `$OUT_DIR`, format from `--format`) and `apply.yaml` (local Core). |
| `examples/` | Generated resolver output (Terraform, Core JSON), **committed** with the catalog change. Never edit by hand. |
| `.devcontainer/` | Dev environment: workspace, disposable DIAL Core, Valkey; `podman/` and `ci/` variants. |
| `.agents/skills/` | Project skills (`.claude/skills` is a symlink to it). `_providers/<prefix>.md` holds all provider knowledge (also read by `validate.py`); `_shared/` the audit loop and the PR procedure (`open-pr.md`). |
| `.out/` | Scratch resolver output (git-ignored). |

## Working rules

- **Regenerate `examples/` before any commit or PR that touches `catalog/` or `ci/`**: `python scripts/examples.py`, then commit `examples/` with the change. CI runs `scripts/examples.py --check` and fails when it is stale.
- **Never fill model data from memory.** Names and versions may postdate your knowledge; use the provider's official pages. Audit tasks: report items you could not verify instead of guessing.
- Start from the closest sibling file; keep its key order and quoting.
- Role data is consumer-owned: do not add roles, groups, credentials or real environment hostnames to the catalog.
- `labels.status` is the hosting provider's own lifecycle stage (AWS card, Azure schedule, Vertex page), never the model vendor's. It only moves forward (`ga` to `eos` to `eol`), and only with official evidence; the one exception is a provider that extended or reverted its own lifecycle (`update-model-status`).
- Issues about adapter support go to `epam/ai-dial-model-provider` (`issueRepo` in the provider files); the adapter READMEs are the source of the *Supported models* tables (`adapterRepo`).
- Do not commit or push unless asked, except in an unattended run (robot), whose only way out is `python scripts/pr.py` (`_shared/open-pr.md`): one PR per scenario and provider, never merged, never force-pushed. Commit and PR titles use the conventional types `feat|fix|docs|test|ci|chore`.
- Run `python scripts/validate.py` before reporting a catalog change as done.

## Skills (`.agents/skills/`)

The mechanical steps of the audit skills are scripts; the agent reads the official pages and writes the patch, and edits by hand only when a script exits 2.

| Skill | Use for |
| --- | --- |
| `add-model` | Create a new model or variant (thinking, google-search, DIAL twin), or fix a model's `overrideName` / `upstreams`. For a model the adapter does not list: label, GitHub issue in `epam/ai-dial-model-provider` (preview and approval first). |
| `edit-model` | Change an existing model's description, features, defaults, interfaces, labels, or add a variant / twin. Never rename or delete a file. |
| `update-model-compat` | Remove `labels.compatible_model_id` and the `extraData` mapping once the adapter lists the model. |
| `update-model-naming` | Audit `displayName` / `displayVersion`. |
| `update-model-pricing` | Audit `spec.pricing`, including conditional (context-tier) prices. |
| `update-model-limits` | Audit `spec.limits` (official context window and max output). |
| `update-model-status` | Audit `labels.status`, `spec.deprecationDate`, `spec.endOfService`, `spec.updatedAt`. |
| `apply-to-core` | Apply the catalog to the local disposable Core and check the result. |
| `release-catalog` | Tag and push a release (only when asked). |
