---
name: edit-model
description: Change facts of an existing model in catalog/models/*.yaml that no audit skill owns (description, descriptionKeywords, features, defaults, inputAttachmentTypes, interfaces, capability / modality labels, iconUrl, data_retention), or add or remove a variant or DIAL twin of an existing model. Use when asked to edit, correct, fix, extend or tweak a model definition. Connection data (overrideName, upstreams, region, compat mapping) goes to add-model; names, prices, limits, status and dates go to the update-model-* skills.
---

# Edit a model

Changes the smallest set of lines of an existing `catalog/models/<name>.yaml`, and the same lines in every file that must agree with it. Rules of the file shape are in `add-model` and `add-model/references/fields.md`; provider knowledge is in `_providers/<prefix>.md`.

## Contract

- **Input**: the model (file name or `overrideName`), what to change, and the official page that supports it. A request without a source for a *fact* (a feature flag, an interface, a description) is not enough: find the source or stop.
- **Output**: a minimal diff, regenerated `examples/`, a report (old to new per field, with its source). PR per `_shared/open-pr.md`: type `fix` (`feat` when it adds a capability, a variant or a twin), branch `<name>-<what>`.
- **Unattended**: never ask. Anything that is not a clean, sourced single-field change is listed under *needs a decision* and left alone.

## Who owns which field

| Field | Skill |
| --- | --- |
| `displayName`, `displayVersion` | `update-model-naming` |
| `pricing` | `update-model-pricing` |
| `limits` | `update-model-limits` |
| `labels.status`, `deprecationDate`, `endOfService`, `updatedAt` | `update-model-status` |
| `labels.compatible_model_id` and its `extraData` mapping | `update-model-compat` (removal), `add-model` (creation) |
| `overrideName`, `upstreams`, `baseUrl`, region, `id` | `add-model` (connection data) |
| everything else: `description`, `descriptionKeywords`, `inputAttachmentTypes`, `features`, `defaults`, `interfaces`, `capability`, `modality`, `iconUrl`, `data_retention`, variant and twin files | this skill |

If the request mixes owners, split it: each owner's change is its own PR.

## Procedure

1. `ls catalog/models | grep -i <family>`; read the target in full, its variants (same `overrideName`) and its DIAL twin (`python scripts/audit.py list --field naming --prefix <p>` marks them).
2. Read `_providers/<prefix>.md` and `add-model/references/fields.md` for the field. Fetch the provider's official page from its Sources section; for a vendor-level fact (description) the vendor page is allowed when the cloud page has none (see `fields.md`).
3. Compare with the sibling of the same vendor and generation: a value that differs from every sibling needs a reason in the report.
4. Edit by hand (`audit.py apply` has no `spec.description` or `features` path), only the requested lines, preserving key order and quoting. **Fix only what was asked.** Another error you notice in the same file (a wrong `modality`, a `max_tokens` above the card's limit) is reported under *needs a decision* with its source, not fixed in the same PR; it is a separate, reviewable change. A field that exists in several files of a variant group but is not in `GROUP_FIELDS` (description, features, interfaces) is changed where the source says it applies; say in the report which files you left alone and why.
5. Adding a variant or a twin: `python scripts/audit.py scaffold --from <existing> --name <new>`, then the `add-model` procedure from step 4 on (the provider file's *Variants* section decides `overrideName`, `displayVersion` and `defaults`). Adding a variant can change the base file's `displayVersion`.
6. `python scripts/validate.py`, `python scripts/examples.py`, `git diff --stat`: every changed line is a field from the request.
7. Report; open the PR (`_shared/open-pr.md`).

## Edge cases

- **Never rename or delete a model file.** Consumers pin names; a removal is a major release. A model the provider retired becomes `eol` through `update-model-status`, and the file stays. In unattended mode a rename or delete request goes to *needs a decision*.
- **`eol` models**: edit only when asked for that model explicitly; audits skip them.
- **Group-wide fields** (`displayName`, `limits`, `pricing`, `status`, dates, `updatedAt`) must stay identical across variants and the DIAL twin; `validate.py` fails otherwise. Do not edit them here.
- **`interfaces`**: only entries the provider file's Interfaces section allows (`openaiResponses` / `anthropicMessages` never for `aws.*` openai-compat or `dial.*`). A claim that a model supports an interface needs a source or a live check; an unverified claim is recorded in the provider file as unverified, like `aws.anthropic.claude-sonnet-4-6` was.
- **`features`, `defaults`**: copy the same vendor's sibling; do not derive from the README, whose example is stale.
- **Description**: one paragraph, the provider's own words. If only a capability list exists, say the description is unverified.
