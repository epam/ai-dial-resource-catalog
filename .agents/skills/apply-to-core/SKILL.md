---
name: apply-to-core
description: Apply the catalog to the local disposable DIAL Core of the devcontainer and check the result through the Core API. Use when asked to test, deploy locally, smoke-test, or try the catalog or a changed resource against a real DIAL Core.
---

# Apply the catalog to the local Core

The devcontainer runs a disposable DIAL Core (`$CORE_URL`, default `http://core:8080`) with a demo admin key (`$CORE_API_KEY`). Core starts empty on every run, so apply the catalog again after a restart. Never point `ci/apply.yaml` at any other Core: it is for local testing only. Details: `.devcontainer/dial-core/README.md`.

## Contract

- **Input**: none (the catalog as it is). **Output**: a report; nothing is committed and no PR is opened. Devcontainer only: it needs the disposable Core. Not part of the robot flow; a PR check cannot replace it.

## Procedure

1. `python scripts/validate.py`. Stop and fix problems first.
2. Plan only, from `ci/`: `ai-dial-catalog-resolver -c apply.yaml --apply --dry-run`. Read the plan.
3. Apply, from `ci/`: `ai-dial-catalog-resolver -c apply.yaml --apply`.
4. Check one resource of each changed kind: `curl -s -H "Api-Key: $CORE_API_KEY" $CORE_URL/v1/models/platform/<name>` (use `/v1/applications/`, `/v1/toolsets/` for the other kinds).
5. On a failure read `/var/dial-core/logs/core.log` (read-only in the workspace). The data under `/var/dial-core/data` is binary; use the API to read content.
6. Report: what was applied, what was checked, and any error with the log line. Do not commit.

## Gotchas

- Core allows only the `platform` bucket; check `metadata.bucket` of the resources.
- Models point at a placeholder `baseUrl`, so they register but cannot serve requests; a successful apply proves the documents are accepted, not that the provider works.
- Resolver output goes to `.out/apply/` (git-ignored); it is not `examples/`.
