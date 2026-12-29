# How to contribute

As an open-source project in a rapidly developing field, we are open to contributions, whether it be in the form of a new model, application or toolset definition, improved infrastructure, or better documentation.

General rules (code of conduct, licensing, review process) are in the [DIAL contributing documentation](https://github.com/epam/ai-dial/blob/main/CONTRIBUTING.md). This page covers what is specific to this repository. For what the repository is and how consumers use it, read [README.md](README.md) and [docs/architecture.md](docs/architecture.md).

## Ground rules

- **Facts come from official sources.** Names, versions, limits, prices, lifecycle dates and training cutoffs must come from the provider's official pages (AWS Bedrock, Azure Foundry, Google Cloud Model Garden, the vendor's own docs). Do not fill them from memory, and say in the PR which page you used.
- **No credentials or environment data.** The catalog holds no secrets, tokens, role data, groups or real hostnames. Environment-specific values are placeholders (`labels`, `baseUrl`) that consumers override.
- **One resource per file** under `catalog/`, named `<name>.yaml`, where `name` equals the file name. Only `catalog/` is read by the resolver: every non-hidden `.yaml`/`.yml` under it is a resource, so keep other YAML outside it.

## Setup

The easiest way is the dev container in `.devcontainer/` (Docker, or `.devcontainer/podman/` for rootless Podman). It provides Python 3.15, the pinned [ai-dial-catalog-resolver](https://github.com/epam/ai-dial-catalog-resolver) and a disposable local DIAL Core. See [docs/development.md](docs/development.md).

Without it you need Python 3.14+ and the resolver on `PATH` (`pip install "git+https://github.com/epam/ai-dial-catalog-resolver.git@0.1.1"`; the version is `RESOLVER_REF` in `.devcontainer/Dockerfile`).

## Making a change

1. Branch from `development`.
2. Add or edit files under `catalog/`. Start from the closest sibling file and keep its key order and quoting. The conventions (naming, labels, `spec` order, interfaces, pricing, upstreams) are in [docs/model-format.md](docs/model-format.md); the other kinds are in [docs/resource-kinds.md](docs/resource-kinds.md).
3. Validate:
   ```bash
   python scripts/validate.py
   ```
4. Regenerate the committed examples, which are the resolver output of `catalog/`:
   ```bash
   python scripts/examples.py
   ```
   Commit `examples/` together with the change. Never edit it by hand. CI runs `python scripts/examples.py --check` and fails when it is stale.
5. Open a pull request. Use [conventional commit](https://www.conventionalcommits.org/) prefixes (`feat:`, `fix:`, `chore:`, `docs:`).

Helpers: `python scripts/audit.py scaffold --from <sibling> --name <new>` creates a new model from a sibling with `# TODO` markers that `validate.py` rejects until filled in; `python scripts/audit.py list --field pricing|limits|status|naming|compat` shows current values.

### AI agents

The `.agents/skills/` directory holds skills (`add-model`, `edit-model`, `update-model-pricing`, `update-model-limits`, `update-model-naming`, `update-model-status`, `update-model-compat`) that automate the steps above for AI coding agents; they are optional. Contributions written with an agent follow the same rules, and you are responsible for checking the result against the official pages.

## Models the adapter does not list

A model can be added with a `compatible_model_id` label while the DIAL adapter does not support it natively. Open an issue in [epam/ai-dial-model-provider](https://github.com/epam/ai-dial-model-provider) and reference it in a `# tracked:` comment on the label (see `.agents/skills/add-model/references/compat-issue.md`).

## Releases

Maintainers release by tag; see [docs/development.md](docs/development.md#releasing). Consumers pin the tag in `catalog.ref`.

## Security

Do not open public issues for vulnerabilities. See [SECURITY.md](SECURITY.md).
