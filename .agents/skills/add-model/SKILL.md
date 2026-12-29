---
name: add-model
description: Create a new model definition in catalog/models/*.yaml, or fix the connection data (overrideName, upstreams extraData, region, compatible_model_id, 404 or endpoint-location errors) of an existing one, following the repo's layout, naming, labels, features, limits, pricing and upstream conventions. Use when asked to add, onboard, register or create a model or a model variant (thinking, reasoning, google-search, web-search, DIAL twin), or to fix a model's upstream.
---

# Add a model

Creates `catalog/models/<name>.yaml`. Every file has the same shape, so the reliable method is: **find the closest existing sibling, copy it, replace every model-specific value with data from the provider's official pages.** Never write a file from scratch and never fill a value from memory; model names here may postdate your knowledge.

Provider knowledge lives in `.agents/skills/_providers/<provider>.md` (one file per `catalog/models/` prefix; `ls .agents/skills/_providers`). Read the one for your prefix first. It holds the naming and `overrideName` rules, source URLs, upstream rules, variants and adapter facts. If no file exists for the prefix, stop and ask.

Related skills own shared fields: `update-model-naming` (`displayName`, `displayVersion`), `update-model-pricing` (`pricing`), `update-model-status` (`labels.status`, `spec.deprecationDate`, `spec.endOfService`, `spec.updatedAt`), `update-model-compat` (removes `labels.compatible_model_id` and the `extraData` mapping once the adapter lists the model).

## Contract

- **Input**: provider, upstream ID (or model name and provider) and which variants / DIAL twin to create. Missing and not derivable from `ls catalog/models`: interactive asks, unattended stops and reports the missing input.
- **Output**: `catalog/models/<name>.yaml` (and variants / twin when asked), regenerated `examples/`, a report with the source page per field. PR per `_shared/open-pr.md`: type `feat`, title `feat: add <Display Name> on <AWS|Azure|GCP>`, branch `add-<model-id>`.
- **Unattended**: never ask. No official page for a field: leave it out as the sibling does and list it. A model the adapter does not list natively gets the `compatible_model_id` label **without** `# tracked:`, and the PR summary carries the issue draft (title and table of `references/compat-issue.md`) under *needs a decision*; an issue is created only after explicit approval, so never by a robot.

## Skeleton

`---` first line, then keys in exactly this order. Blank line before `baseUrl`. Omit optional blocks the sibling omits; never reorder.

```yaml
---
apiVersion: catalog.dialx.ai/v1alpha1
kind: Model
name: <provider>.<id>            # equals the file name without .yaml
labels: {adapter, capability, modality, status}   # optional: data_retention, compatible_model_id (see the provider file)
metadata:
  path: <name>                   # same as name
spec:
  type, displayName, displayVersion, author, provider, deprecationDate, endOfService, updatedAt,
  iconUrl, description, descriptionKeywords,
  inputAttachmentTypes, features, defaults, limits, pricing

  baseUrl: <placeholder> # placeholder, set per environment   # per provider file
  overrideName: ...
  interfaces: {...}              # see references/fields.md
  upstreams: ...                 # per provider file
  # userRoles: []                 # commented out, as in every model file
  defaultHeaders: {}
  interceptors: []
```

`scripts/validate.py` rejects `spec` keys the resolver's public model schema does not list. `spec.provider` is the provider file's `platform`; `labels.adapter` and `baseUrl` come from its frontmatter. `endpoint` and `responsesEndpoint` are not used in the catalog. Field-by-field rules are in `references/fields.md`. For `type: embedding` or media models (image, video, audio), also read `references/non-chat.md`.

## Procedure

1. Confirm provider, upstream ID and variants with the user if the request leaves them open ("add Claude Opus 5.5": AWS, GCP, or both?). Run `ls catalog/models | grep -i <family>`. If the model exists, you are editing, not adding.
2. Read `_providers/<provider>.md`.
3. Pick the sibling: same prefix, same vendor, closest generation and tier. Read it in full, then `python scripts/audit.py scaffold --from <sibling> --name <new> [--override ID] [--display-name N] [--display-version V]` copies it with the new name, path and optional names, drops dates and `updatedAt`, and marks description, limits and pricing with `# TODO`; `validate.py` fails until every marker is replaced with the model's own official value.
4. Fetch the official pages listed under the provider's Sources and collect: model ID, description, context and output limits, modalities, tool and caching support, lifecycle, price (AWS: `python .agents/skills/update-model-pricing/scripts/price.py aws --model <overrideName>` prints the standard rows of a model that is not in the catalog yet).
5. Write the file by editing the copy; keep the skeleton order and the sibling's quoting. Quote values YAML would read as numbers or dates (`"2026-09-29"`, `"001"`, `"1.0"`).
6. Apply the shared rules: names, price and status via the related skills; upstreams via the provider file's Upstreams section. If the adapter does not list the model natively (`aws.*`, `gcp.*`), also read `references/compat-issue.md`: add the `labels.compatible_model_id` mirror label and offer a GitHub issue in the provider file's `issueRepo` (`epam/ai-dial-model-provider`; preview and explicit approval first).
7. Create variant files and DIAL twins only when asked. Variants are described in the provider file; twins in `_providers/dial.md`.
8. Validate: `python scripts/validate.py`. Fix every problem it reports for your files.
9. Compare to the sibling: `diff catalog/models/<sibling>.yaml catalog/models/<new>.yaml`. Every changed line should be a model-specific fact; any unchanged model-specific value (description, limits, price) is a leftover to fix. The scaffold also keeps the sibling's `capability`, `modality`, `features`, `inputAttachmentTypes`, `iconUrl` and `defaults` without a marker: check each against the card, and report the ones you could not confirm.
10. Regenerate the examples: `python scripts/examples.py`, and include `examples/` in the commit/PR (CI fails when it is stale).
11. Report: the files created; for each field its source page; anything unverified or copied from the sibling without confirmation; open questions. Open the PR only as `_shared/open-pr.md` says (interactive: when asked).

## Variants

Several files can share one `overrideName` (thinking, search, reasoning, without-thinking). They keep identical `displayName`, `limits`, `pricing`, `status` and `upstreams`, so a change to one needs the same change in the others; `scripts/validate.py` fails when they disagree. Adding a variant can change the base file's `displayVersion`; the provider file says when.

## Gotchas

- Never copy another model's `description`, `limits` or `pricing` "temporarily". A plausible wrong number survives review.
- If a value cannot be found, leave it out as the sibling does and list it in the report. Third-party summaries are not sources.
- Wrong upstream values fail at runtime, not in validation; follow the provider file's Upstreams steps.
