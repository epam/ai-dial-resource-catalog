# Architecture

The catalog (models, applications, toolsets, application type schemas) is the base layer of a layered configuration pipeline run by
[ai-dial-catalog-resolver](https://github.com/epam/ai-dial-catalog-resolver) 0.1+.
This document covers only what this repository owns; the resolver README is the reference for
configuration, selection, layering, value references and output formats.

```
ai-dial-resource-catalog (catalog/)          <- this repo, pinned by git ref
        ↓
consumer repo (one config per environment: groups/, resources/ overrides, selection)
        ↓
ai-dial-catalog-resolver  ->  model.<name>.tf | .tf.json | .json | .yaml
        ↓
Terraform (aidial_model, aidial_role, ...)  or  DIAL Core
```

## Ownership

| Entity | Data | Shape |
|---|---|---|
| `Model` | this repo (`catalog/models/`) | resolver (`ai-dial-catalog-resolver --print-schema model`) |
| `Application`, `ToolSet` | this repo (`catalog/application/`, `catalog/toolsets/`) | resolver (`--print-schema application`, `--print-schema toolset`) |
| `ApplicationTypeSchema` | this repo (`catalog/applicationtypeschemas/`) | none published; only the envelope is checked |
| `Role` | consumer repo (`resources/`, or `resources.roles.include` from a catalog) | resolver (`--print-schema role`) |
| `Group` | consumer repo (`groups/`), never in a catalog | resolver |

A model grants roles access through `spec.userRoles` (an array of role names); limits live in the
role documents. Role names are tenant-specific, so role data does not belong in this catalog.

## How the resolver reads this repo

- Documents are identified by `(kind, name)`; folders and file names carry no meaning to the
  resolver, only `kind:` does. By convention a model file is `catalog/models/<name>.yaml`.
- The resolver scans `catalog.path` recursively and reads every non-hidden `*.yaml`/`*.yml`. Only
  `catalog/` holds resources; `ci/` and `scripts/` stay outside it.
- Top-level fields are limited to `apiVersion`, `kind`, `name`, `labels`, `metadata`, `spec`.
  `apiVersion` is `catalog.dialx.ai/v1alpha1`.
- Layer order: catalog document, then groups, then `resources/` overrides, then `@{...}` references.
  Maps merge recursively, arrays are replaced, `null` deletes a key. Overriding `upstreams`
  therefore means repeating `extraData`.
- Terraform output converts camelCase keys to snake_case except inside `features`, `defaults`,
  `defaultHeaders`, `extraData` and `secretExtraData`, which are written as authored.
- The resolver's public schemas (`--print-schema <kind>`) are the single source of truth for structure; this repo keeps no schema of its own. `ai-dial-catalog-resolver --validate` (with `validate: error` in `ci/*.yaml`) checks resolved documents against them. The schemas ignore unknown properties, so `scripts/validate.py` also rejects top-level and `spec` keys they do not list, and checks the catalog conventions. CI runs both. Models are selected by default; `ci/*.yaml` select the other kinds present in `catalog/` (`resources.<section>.include`), so a new kind needs an entry there or the resolver neither validates nor renders it.

## Placeholders

Every model carries a placeholder `baseUrl` (`http://dial-model-provider/compat/<adapter>` of the `ai-dial-model-provider` service, with `<adapter>` = `bedrock`, `openai`, `vertexai` or `dial` for `dial.*`), `interfaces` with `mode: passthrough` entries, `userRoles: []`,
`defaultHeaders: {}`, `interceptors: []` (a decision model served by the model-provider plugin has plugin interfaces instead and no `baseUrl`; see [model-format.md](model-format.md#plugin-interfaces)) and, for non-GCP models, mostly `upstreams: []`. Consumers
replace `baseUrl` and fill the rest in per environment; `endpoint` and `responsesEndpoint` are not used. GCP models set `spec.upstreams[].extraData` (`region`; `compatible_model_id` only while the adapter does not list the model, mirrored by `labels.compatible_model_id`);
see the Upstreams section of `.agents/skills/_providers/gcp.md`.

## Examples

`examples/terraform/` and `examples/core/` are the resolver output of `catalog/` (one config, `ci/resolve.yaml`, with
`catalog: {location: .., path: catalog/}`; the format comes from `--format`, the output dir from `$OUT_DIR`). The developer regenerates them with
`scripts/examples.py` and commits them in the same branch as the catalog change. CI
(`scripts/examples.py --check`) regenerates, compares and fails on any difference; it never pushes.

## Maintenance skills (optional, for AI agents)

`.agents/skills/` holds `add-model` plus audits for `displayName` / `displayVersion`
(`update-model-naming`), `spec.pricing` (`update-model-pricing`), `spec.limits` (`update-model-limits`) and `labels.status`, its dates and `spec.updatedAt`
(`update-model-status`). Provider knowledge (naming rules, sources, upstreams, variants, adapter
facts) lives once per provider in `.agents/skills/_providers/<prefix>.md`; the YAML frontmatter
of those files (provider/adapter pairing, `baseUrl` placeholder, upstream rule) is read by
`scripts/validate.py`, so a new provider is one new file. `_shared/audit-loop.md` is the common
audit procedure.
