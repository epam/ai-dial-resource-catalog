# Schema and validation

This repository keeps no schema of its own. The structure of each document is defined by the public JSON Schema (draft 2020-12)
of [ai-dial-catalog-resolver](https://github.com/epam/ai-dial-catalog-resolver), printed by
`ai-dial-catalog-resolver --print-schema <kind>`. CI (pinned resolver `0.1.1`) runs two checks:

```bash
OUT_DIR=.out/validate ai-dial-catalog-resolver -c ci/resolve.yaml --validate   # resolved documents against the public schemas
python scripts/validate.py                                                     # every catalog document plus the catalog conventions
```

## What `scripts/validate.py` checks

The public schemas ignore unknown properties, so the script adds:

- every `catalog/**/*.yaml` document against the public schema of its `kind` (Model, Application, ToolSet, ...; `ApplicationTypeSchema`
  has none, so only its envelope is checked);
- unknown top-level and `spec` keys are rejected;
- `name` and `metadata.path` against the file name, and `(kind, name)` uniqueness;
- for models: labels, the `spec.provider` / `labels.adapter` pairing, `baseUrl`, `interfaces`, `upstreams`, plugin interfaces (`dial-plugin://` URL, keys, adapter, no `baseUrl` on a plugin-only model; see [model-format.md](model-format.md#plugin-interfaces)), pricing shape, dates, status, variant groups and
  DIAL twins that disagree on shared fields, and leftover `# TODO` markers from `scripts/audit.py scaffold`.

The provider rules (pairing, `baseUrl` placeholder, upstream rule) are read from the frontmatter of `.agents/skills/_providers/*.md`,
so a new provider is one new file there.

Timestamps such as `displayVersion: 2026-04-24` are kept as strings, as the resolver and DIAL Core do.

## Running it

The dev container provides the resolver (Python 3.14+) on `PATH`. Outside it, install the resolver and run the script with
`ruamel.yaml` and `jsonschema` available. `--schema-dir DIR` (`<kind>.json` files) replaces the calls to the resolver.

Role and group shapes also come from the resolver (`--print-schema role`, `--print-schema group`); their data lives in the consumer repository.
