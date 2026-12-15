---
name: update-model-status
description: Audit and update the `labels.status` (ga / eos / eol), the `spec.deprecationDate` / `spec.endOfService` dates, and the `spec.updatedAt` training date of models in catalog/models/*.yaml against the cloud providers' official lifecycle and model pages. Use when asked to actualize, refresh, or check model status, end of life, end of support, deprecations, or training dates.
---

# Update model status

Sets `labels.status` to the provider's current lifecycle state, records the provider's lifecycle dates in `spec.deprecationDate` and `spec.endOfService`, and records the provider's training-data cutoff in `spec.updatedAt`. Follow `_shared/audit-loop.md`; the lifecycle pages and each provider's wording are in the *Sources* (Lifecycle) section of `_providers/<prefix>.md`.

## Status values

| Value | Meaning | Provider wording |
| --- | --- | --- |
| `ga` | Available and supported. Includes Preview models with no announced shutdown. | Active, GA, Preview |
| `eos` | End of support: still works, but scheduled for retirement, closed to new customers, or no longer maintained. | Legacy, Deprecated, public extended access, announced retirement date in the future |
| `eol` | End of life: removed, requests fail. | EOL, Retired, Discontinued, shutdown date in the past |

Status moves forward only: `ga` to `eos` to `eol`. Never downgrade unless the provider reverted the notice, and then tell the user.

## Date fields

| Field | Meaning | Provider wording |
| --- | --- | --- |
| `spec.deprecationDate` | The date from which existing deployments keep working but the provider officially designates the model deprecated. | AWS "Legacy" date, Azure "Deprecation date", GCP deprecation / release-of-deprecation date |
| `spec.endOfService` | The date the provider ends access to the model; it is also unavailable through DIAL from then. | AWS "EOL date", Azure "Retirement date", GCP "Discontinuation date" |
| `spec.updatedAt` | The provider's published training-data cutoff for the model, the date the model was trained up to. | Model card / model page "training data cutoff", "knowledge cutoff", "training data up to" |

- `deprecationDate` and `endOfService` are optional. Write them as quoted ISO strings (`deprecationDate: "2026-03-01"`) in `spec`, right after `provider`, in that order.
- `updatedAt` is optional, goes after `endOfService` in `spec`, and is an integer: epoch milliseconds at UTC midnight of the cutoff day (dial-core requires a number; `2026-06-01` is `1780272000000`). A month-only cutoff ("June 2026") is stored as the 1st of that month (`2026-06-01`), the agreed convention, not a published day. Leave `updatedAt` out and report the model as unverified only when no month or day is published. A pretraining-only cutoff, or separate pre- and post-training cutoffs, is not "the" cutoff: report it and leave the field out. Where to look is in the *Training cutoff* source of each provider file. Never use the release date or a page's "last updated" date for it. Anthropic publishes both a "reliable knowledge cutoff" and a "training data cutoff" (they differ for Haiku 4.5, Opus 4.6, Sonnet 4.x); use the **reliable knowledge cutoff** for every Claude file, whichever cloud: it is the "knowledge cutoff" the other vendors publish, and the existing `aws.*`, `azure.*` and `gcp.*` Claude files already use it, so one model carries one date everywhere.
- Set only a date the official page states. If the provider publishes one date and not the other, set that one and report the other as unverified. Never derive or estimate a date.
- `eos` / `eol` models should carry the dates the provider published. A `ga` model may carry `endOfService` when the provider's schedule lists one (Azure does for GA models); the status stays `ga` while the provider's lifecycle column says GA/Active. `deprecationDate` must not be after `endOfService`.
- Variants sharing one `overrideName`, and `dial.*` twins, get the same dates and `updatedAt` as the base file.
- Dates are per region for AWS; use the us regions and note any difference in the report.
- A provider can move a date. Re-check dates of `eos` models on every audit, and compare `endOfService` to today: status `eos` with `endOfService` in the past becomes `eol`.

## Procedure

0. `python .agents/skills/update-model-status/scripts/status.py due` lists, from the catalog alone: `eos` with a past `endOfService` (candidates for `eol`), `ga` with a past `endOfService`, `eos` / `eol` without dates, and models with no `updatedAt`. Start from it; it needs no network. `status.py date-ms YYYY-MM-DD` prints the epoch ms.
1. Run the audit loop for `labels.status`: `python scripts/audit.py list --field status`. Models with no `status` label are anomalies; report them and ask before adding.
2. Skip `eol` models for status (but still fill their missing dates). Re-check `ga` and `eos` (an `eos` model may have reached its date). Compare every date against today.
3. Decide per model with the table above, using the provider file's lifecycle wording. Variants sharing one `overrideName` get the same status.
4. For `eos` and `eol` models, also read the provider's deprecation and retirement dates and set or correct `spec.deprecationDate` / `spec.endOfService` (see above). Re-check `eol` models only for missing dates.
5. For every model without a `spec.updatedAt`, read the training-data cutoff from the provider's model page. Set it when the page states a month or a day; otherwise report the model as unverified.
6. Patch only `labels.status` (refused if it would move backward), `spec.deprecationDate`, `spec.endOfService` (`"YYYY-MM-DD"`) and `spec.updatedAt` (give `"YYYY-MM-DD"`; the script writes epoch ms and inserts a missing key in the documented order). `null` deletes a date. Audit loop steps 6-7.

## Gotchas

- Provider dates can be per region (AWS); see the provider file for which regions count.
- Legacy (AWS) and Deprecated (Azure) mean `eos`, not `eol`.
- Preview aliases have per-version dates; the alias is `eol` only when every version is retired.
- `updatedAt` is a training cutoff, not a release or update date; a newer snapshot of the same family has its own cutoff.
