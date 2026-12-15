# DIAL Resource Catalog (Base Repository)

**Source of truth** for [DIAL](https://dialx.ai) platform resources: models, applications, toolsets and application type schemas.

This repository holds canonical resource documents (YAML). It deploys nothing: consumer repositories
point [ai-dial-catalog-resolver](https://github.com/epam/ai-dial-catalog-resolver)
(0.1+) at it, layer groups and per-environment overrides on top, and deploy the result
(Terraform or DIAL Core JSON). See [docs/architecture.md](docs/architecture.md).

## Repository Structure

```file-tree
ai-dial-resource-catalog/
├── catalog/                 # resource root: everything here must be a valid resource document
│   ├── models/              # kind Model: one file per model (aws.*, azure.*, gcp.*, dial.*)
│   ├── application/         # kind Application
│   ├── toolsets/            # kind ToolSet
│   └── applicationtypeschemas/  # kind ApplicationTypeSchema
├── examples/                # generated resolver output of catalog/ (terraform/, core/); committed
├── scripts/                 # validate.py, examples.py, audit.py (+ shared _lib.py)
├── ci/                      # resolver configs (resolve.yaml, apply.yaml)
├── .github/                 # CI workflow, issue and PR templates
├── .devcontainer/           # compose dev environment (workspace + DIAL Core), podman/ and ci/ variants
├── .agents/skills/          # maintenance skills for AI agents, _providers/ knowledge
├── docs/                    # documentation (see below)
├── AGENTS.md                # guidance for AI coding agents
└── CONTRIBUTING.md          # how to contribute
```

Only `catalog/` is read by the resolver. Keep tooling YAML (`ci/`, workflows) outside it: the
resolver treats every non-hidden `*.yaml`/`*.yml` under `catalog.path` as a resource document.

## Resource kinds

| Kind | Folder |
|---|---|
| `Model` | `catalog/models/` |
| `Application` | `catalog/application/` |
| `ToolSet` | `catalog/toolsets/` |
| `ApplicationTypeSchema` | `catalog/applicationtypeschemas/` |

All kinds share the envelope `apiVersion`, `kind`, `name`, `labels`, `metadata`, `spec`; `name` equals the file name. Anything
environment-specific is a placeholder that the consumer overrides; the catalog holds no credentials, role data or groups.
Details: [docs/resource-kinds.md](docs/resource-kinds.md).

A model, in short (full format and conventions: [docs/model-format.md](docs/model-format.md)):

```yaml
---
apiVersion: catalog.dialx.ai/v1alpha1
kind: Model
name: aws.anthropic.claude-opus-4-8   # equals the file name; <cloud>.<model-id>
labels:
  adapter: bedrock
  capability: coding
  modality: text-image
  status: ga                          # ga | eos | eol
spec:
  type: chat
  displayName: Claude Opus 4.8
  author: Anthropic
  provider: aws                       # aws | gcp | azure | dial
  pricing: {unit: token, prompt: "0.000005", completion: "0.000025"}
  overrideName: global.anthropic.claude-opus-4-8   # provider-side model id
  baseUrl: http://dial-model-provider/compat/bedrock # placeholder, set per environment
  # ... (full spec)
```

## Consumer Integration

```yaml
# consumer config for ai-dial-catalog-resolver 0.1
catalog:
  location: https://github.com/epam/ai-dial-resource-catalog.git
  ref: v1.2.3          # branch, tag or full SHA
  path: catalog/
```

One config file describes one environment. Output files are named `<kind>.<name>.<ext>` (for example `model.<name>.tf`).

## Documentation

| Page | Contents |
|---|---|
| [docs/architecture.md](docs/architecture.md) | Layering, ownership, how the resolver reads this repository |
| [docs/resource-kinds.md](docs/resource-kinds.md) | The four resource kinds, the envelope and the placeholder rules |
| [docs/model-format.md](docs/model-format.md) | Model file format and conventions |
| [docs/validation.md](docs/validation.md) | Schema and the checks CI runs |
| [docs/development.md](docs/development.md) | Dev container, commands, examples, CI, releasing |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Report security issues as described in [SECURITY.md](SECURITY.md).

## License

Apache License 2.0, Copyright 2026 EPAM Systems, Inc. See [LICENSE](LICENSE).
