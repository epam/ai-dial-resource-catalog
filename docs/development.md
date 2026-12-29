# Development

## Environment

The recommended setup is the dev container in `.devcontainer/` (Docker; `.devcontainer/podman/` for rootless Podman). One compose file
starts a workspace, a disposable [DIAL Core](https://github.com/epam/ai-dial-core) and Valkey; nothing runs on the host and nothing is published.
The image bakes in the pinned resolver (`RESOLVER_REF` in `.devcontainer/Dockerfile`), Terraform and `gh`.

- Optional developer settings (git identity, `GH_TOKEN`) go in `~/devcontainer.env`; see [.env.example](../.env.example).
- The local Core, its demo key and how to apply the catalog to it: [.devcontainer/dial-core/README.md](../.devcontainer/dial-core/README.md).
- `.devcontainer/ci/` is the headless variant CI uses. It needs no secrets or variables.

## Commands

```bash
python scripts/validate.py                       # conventions and schema checks (CI runs it)
python scripts/examples.py [--check]             # regenerate examples/terraform and examples/core (--check: fail on drift, CI)
python scripts/audit.py list --field limits|pricing|status|naming|compat [--skip-eol] [--prefix P]
python scripts/audit.py apply patch.json [--write]       # JSON patch -> minimal line edits in every variant/twin, then validate
python scripts/audit.py scaffold --from <sibling> --name <new> [--override ID]   # new model from a sibling, TODO markers until filled
python scripts/pr.py check|open --type feat|fix|docs|test|ci|chore --slug S --title T --summary-file F [--dry-run]   # branch, commit, push, PR (PR_REPO, PR_BASE, GH_TOKEN)

# Resolver dry run (from ci/; OUT_DIR is required)
OUT_DIR=../.out/tf   ai-dial-catalog-resolver -c resolve.yaml --format tf
OUT_DIR=../.out/core ai-dial-catalog-resolver -c resolve.yaml --format json
OUT_DIR=../.out/v    ai-dial-catalog-resolver -c resolve.yaml --validate

# Apply to the local Core (from ci/; CORE_URL and CORE_API_KEY are set by the dev container)
ai-dial-catalog-resolver -c apply.yaml --apply [--dry-run]
```

## Examples

`examples/terraform/` (`.tf`) and `examples/core/` (DIAL Core JSON) are the resolver output of `catalog/`. They are generated: never edit them by hand.
Run `python scripts/examples.py` before every commit that touches `catalog/` or `ci/` and commit `examples/` with the change.

## CI

`.github/workflows/ci.yml` runs two jobs in the `.devcontainer/ci` container: `validate` (the two checks in [validation.md](validation.md)) and
`examples` (`scripts/examples.py --check`, which fails when the committed `examples/` differs from a fresh resolver run). CI never pushes.
Actions are pinned by commit SHA.

## Releasing

1. Validate and regenerate `examples/`, as above; merge to `development`.
2. Tag: `git tag -a vX.Y.Z -m "Release vX.Y.Z"`.
3. Push: `git push origin development --tags`.
4. Consumers bump `catalog.ref` (see the [README](../README.md#consumer-integration)).
