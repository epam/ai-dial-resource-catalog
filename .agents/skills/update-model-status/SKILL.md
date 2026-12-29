---
name: update-model-status
description: Audit and update the `labels.status` (ga / eos / eol), the `spec.deprecationDate` / `spec.endOfService` dates, and the `spec.updatedAt` training date of models in catalog/models/*.yaml against each cloud provider's own lifecycle stages (AWS Bedrock Active / Legacy / EOL, Azure Foundry GA / Legacy / Deprecated / Retired, Google Vertex AI GA / Deprecated / Retired), not the model vendor's. Use when asked to actualize, refresh, or check model status, end of life, end of support, deprecations, or training dates.
---

# Update model status

Sets `labels.status` to the **hosting provider's** current lifecycle state of the model on that platform, records the provider's lifecycle dates in `spec.deprecationDate` and `spec.endOfService`, and records the provider's training-data cutoff in `spec.updatedAt`. Follow `_shared/audit-loop.md`; each provider's stages, wording, sources and traps are in the *Lifecycle* section of `_providers/<prefix>.md`, which is the authority for the mapping below.

## Contract

- **Input**: optional provider scope (`--prefix aws|azure|gcp`); default is every provider, one PR each.
- **Output**: edits to `labels.status`, `spec.deprecationDate`, `spec.endOfService`, `spec.updatedAt`, regenerated `examples/`, and a report (old to new, provider source, date read). PR per `_shared/open-pr.md`: type `fix`, title `fix: update status of <n> <Provider> model(s)`, branch `status-<provider>-<YYYY-MM-DD>`.
- **Unattended**: two official sources disagreeing (Azure schedule page against the Models API, a Gemini Developer API date against Vertex) is a *needs a decision* item: keep the catalog value. A backward move needs `"revert": true` and the provider's own page as `source`. Never write `updatedAt` from a guess.

## Which lifecycle counts

The status of `aws.*`, `azure.*` and `gcp.*` is the state **AWS Bedrock, Azure Foundry or Google Vertex AI** gives the model, never the model vendor's. Anthropic, OpenAI, Meta or Mistral deprecating a model says nothing about its status on a cloud, and the cloud's dates may differ from the vendor's by months. The same Claude model can be Legacy on Bedrock, GA on Azure and shut down on Vertex at the same time. Vendor pages are never a source for `status`, `deprecationDate` or `endOfService`. `dial.*` twins copy the matching `azure.*` file.

Each provider uses its own words, so decide from what the stage allows, then check the provider file:

| `labels.status` | Meaning | AWS Bedrock | Azure Foundry | GCP Vertex AI |
| --- | --- | --- | --- | --- |
| `ga` | Available; new customers and deployments can adopt it. A scheduled retirement date may exist. | Active | Preview, GA, **Legacy** | Preview, GA (a Gemini retirement date in the future is still GA), Claude / open model not deprecated |
| `eos` | End of support: still works for existing users, closed to new customers or officially deprecated with a shutdown date. | **Legacy** (including public extended access) | **Deprecated** | `Launch stage: Deprecated` (Claude / partner MaaS); past the "Deprecation date" (open models MaaS) |
| `eol` | End of life: removed, requests fail. | EOL (card `EOL: <date>`), EOL date passed | **Retired** (`410 Gone`), retirement date passed | Retired / "shut down" (partner and open MaaS), retirement date passed (Gemini) |

Traps that produced wrong statuses:
- **One word, different meaning.** AWS "Legacy" is `eos`; Azure "Legacy" is `ga` (still open to new deployments); Azure "Deprecated" is `eos`, but in the Azure Models API `lifecycleStatus: Deprecated` means *Retired* (`eol`) and `Deprecating` means docs "Deprecated" (`eos`). GCP "deprecated" is `eos` only for Claude and open models; Gemini has no deprecated stage.
- **A future retirement date is not `eos`.** Azure and Gemini GA models carry a retirement date from launch (Azure at least 6 or 12 months out) and stay `ga` until the date or until the provider moves them to Legacy / Deprecated.
- **A minimum is not a date.** AWS `EOL no sooner than`, GCP `or later` / `Not sooner than`, Azure Preview "not sooner than" are availability floors: never write them to `endOfService`, and never turn a passed floor into `eol`.
- **A passed retirement date is `eol`** even when the provider's table still says GA (Azure's own rule; GCP GA tables lag the "Retired" table).
- **Pages are incomplete.** AWS's Legacy page omits models whose cards say Legacy; read the model card (see `_providers/aws.md`).

Status moves forward only: `ga` to `eos` to `eol`. The exception is a provider that reverted or extended its own lifecycle (Azure moved `gpt-4o-transcribe` from a 2026-10-15 retirement to 2027-02-26): then correct the status with `"revert": true` and the provider page as `source` in the patch entry, and tell the user. Never downgrade on a guess or on a vendor page. Provider stages and dates that disagree between two official sources of one provider: keep the catalog value and report both.

## Date fields

| Field | Meaning | AWS | Azure | GCP |
| --- | --- | --- | --- | --- |
| `spec.deprecationDate` | The date from which the provider officially designates the model deprecated; existing deployments keep working. Only on `eos` / `eol`; a `ga` model has none. | card `Legacy date` | the date the page states the model entered Deprecated, if it does | Claude / partner: "deprecated as of"; open models: "Deprecation date" |
| `spec.endOfService` | The date the provider ends access; it is also unavailable through DIAL from then. | card `Model EOL date` | "Retirement date" | Gemini and Claude GA: a fixed "Retirement date"; deprecated: "shut down on" / "Retirement date" |

- `spec.updatedAt` is the provider's published training-data cutoff for the model, the date the model was trained up to (model card / page: "training data cutoff", "knowledge cutoff", "training data up to").
- `deprecationDate` and `endOfService` are optional. Write them as quoted ISO strings (`deprecationDate: "2026-03-01"`) in `spec`, right after `provider`, in that order.
- `updatedAt` is optional, goes after `endOfService` in `spec`, and is an integer: epoch milliseconds at UTC midnight of the cutoff day (dial-core requires a number; `2026-06-01` is `1780272000000`). A month-only cutoff ("June 2026") is stored as the 1st of that month (`2026-06-01`), the agreed convention, not a published day. Leave `updatedAt` out and report the model as unverified only when no month or day is published. A pretraining-only cutoff, or separate pre- and post-training cutoffs, is not "the" cutoff: report it and leave the field out. Where to look is in the *Training cutoff* source of each provider file. Never use the release date or a page's "last updated" date for it. Anthropic publishes both a "reliable knowledge cutoff" and a "training data cutoff" (they differ for Haiku 4.5, Opus 4.6, Sonnet 4.x); use the **reliable knowledge cutoff** for every Claude file, whichever cloud: it is the "knowledge cutoff" the other vendors publish, and the existing `aws.*`, `azure.*` and `gcp.*` Claude files already use it, so one model carries one date everywhere.
- Set only a date the official page states. If the provider publishes one date and not the other, set that one and report the other as unverified. Never derive or estimate a date.
- `eos` / `eol` models should carry the dates the provider published. A `ga` model may carry `endOfService` when the provider lists a **fixed** retirement date (Azure for every GA, Legacy and Preview row; Gemini and some Claude models on Vertex); the status stays `ga` until that date or until the provider's own stage changes. A `ga` model has no `deprecationDate`. `deprecationDate` must not be after `endOfService`. Floors ("no sooner than", "or later", `EOL no sooner than`) are not dates.
- Variants sharing one `overrideName`, and `dial.*` twins, get the same dates and `updatedAt` as the base file.
- Dates are per region for AWS; use the us regions and note any difference in the report.
- A provider can move a date, either way: Azure extended `gpt-4o-transcribe` from 2026-10-15 to 2027-02-26 after the catalog had marked it `eol`. Re-check dates of `eos` and `eol` models on every audit, and compare `endOfService` to today: status `eos` with `endOfService` in the past becomes `eol`.

## Procedure

0. **AWS first: `python .agents/skills/update-model-status/scripts/status.py cards [--out patch.json]`.** It downloads all Bedrock model cards (about 150, ten seconds), matches every `aws.*` file on its `overrideName` and prints `MISMATCH` (status or dates differ from the card), `REVIEW` (a backward move, never patched), `NO-CARD` and `AMBIGUOUS` lines; `--out` writes the `audit.py apply` patch. Do not fetch cards one by one with WebFetch, and do not trust the lifecycle page alone: it omits models. Read by hand only what the script lists as `NO-CARD` / `AMBIGUOUS` / `UNKNOWN`. Then `python .agents/skills/update-model-status/scripts/status.py due` lists, from the catalog alone: `eos` with a past `endOfService` (candidates for `eol`), `ga` with a past `endOfService`, `eos` / `eol` without dates, internally inconsistent entries (`ga` with a `deprecationDate`, `eos` whose `deprecationDate` is still ahead, `eol` whose `endOfService` is still ahead), and models with no `updatedAt`. Start from it; it needs no network. `status.py date-ms YYYY-MM-DD` prints the epoch ms.
1. Run the audit loop for `labels.status`: `python scripts/audit.py list --field status`. Models with no `status` label are anomalies; report them and ask before adding (unattended: list them under *needs a decision*, add nothing).
2. Do not use `--skip-eol` for status: re-check `eol` models too against the provider's current table, because a provider can extend or revert (see above). Compare every date against today.
3. Read the **provider's own** source for each model (the *Lifecycle* section of its provider file: the Bedrock model card, the Azure retirement schedule, the Vertex versions / partner / open-model page), never the vendor's page. Decide from its stage with the tables above; match the exact version row (Azure) or model ID (AWS card, GCP page). Variants sharing one `overrideName` get the same status. A model you cannot find on the provider's page is `unverified`, not `ga`.
4. Read the provider's dates and set or correct `spec.deprecationDate` / `spec.endOfService` (see above), for `eos` and `eol` models and for `ga` models with a fixed retirement date.
5. For every model without a `spec.updatedAt`, read the training-data cutoff from the provider's model page. Set it when the page states a month or a day; otherwise report the model as unverified.
6. Patch only `labels.status` (refused if it would move backward; add `"revert": true` and a `source` to the entry only when the provider itself extended or reverted), `spec.deprecationDate`, `spec.endOfService` (`"YYYY-MM-DD"`) and `spec.updatedAt` (give `"YYYY-MM-DD"`; the script writes epoch ms and inserts a missing key in the documented order). `null` deletes a date. Audit loop steps 6-7.

## One provider at a time

`pr.py` takes the whole working tree, so an audit that touches several providers is a loop, each round from a clean base tip (`_shared/open-pr.md`): fetch and `git switch --detach FETCH_HEAD`; audit one provider (`audit.py list --field status --prefix aws`); patch; `python scripts/examples.py`; `pr.py open` (it returns the tree to the base tip); next provider. A provider with no change opens no PR.

## Gotchas

- Provider dates can be per region (AWS); see the provider file for which regions count.
- AWS Legacy and Azure / GCP Deprecated mean `eos`, not `eol`; Azure Legacy is `ga`; the Azure API's `Deprecated` is `eol`.
- Check the model on every cloud separately: `aws.anthropic.claude-sonnet-4-5-*` is `eos`, while the same vendor model on Azure or GCP follows its own page.
- Preview aliases have per-version dates; the alias is `eol` only when every version is retired.
- `updatedAt` is a training cutoff, not a release or update date; a newer snapshot of the same family has its own cutoff.
