---
prefix: gcp
platform: gcp
provider: gcp-vertex-ai
adapter: vertex
baseUrl: http://dial-model-provider/compat/vertexai
upstreams: gcp-extra-data
adapterRepo: epam/ai-dial-adapter-vertexai
issueRepo: epam/ai-dial-model-provider
---

# GCP Vertex AI (`gcp.*`)

Read by `add-model` and the `update-model-*` skills. The frontmatter above is machine-read by `scripts/validate.py`.

## Identity

- `name` = `gcp.<overrideName>` plus a variant suffix, e.g. `gcp.claude-opus-5@default`, `gcp.gemini-3.8-flash-with-thinking`.
- `overrideName` = the Vertex model ID (`claude-opus-5@default`, `gemini-3.8-flash`). One ID can back several files (variants).
- `author`: `Anthropic` for `claude-*`, `Google` for Gemini, embeddings and Veo.
- Gemini `displayVersion`: absent for a lone file; once variants exist the plain file becomes `Stable` (or `Preview`). Claude on GCP has no version.
- Examples (as of 2026-11-03): `gcp.claude-opus-5@default`, `gcp.gemini-3.8-flash`.
- `labels.data_retention: required` for `claude-fable-*`: the model card says it is within the Advanced AI Safety Addendum (prompts and responses stored up to 30 days) and prompt-response sharing with Anthropic must be enabled for each model location (checked 2026-12-09 on the Fable 5 / 5.1 / 5.2 pages; the Opus 4.6-5.5, Sonnet 4.6-5.5 and Haiku 4.5 / 5.5 pages have no such notice). Gemini models were not audited. See `docs/model-format.md`.

## Sources

- **Catalog**: Gemini https://docs.cloud.google.com/vertex-ai/generative-ai/docs/models (read past offset 100000); Claude https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/partner-models/claude and the per-model pages under it; others https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/model-garden/explore-models.
- **Naming** (`update-model-naming`): Anthropic models have no `displayVersion`. Gemini with one form: none. Gemini with several forms: plain `Stable`, variants `Stable (details)`. Use `Preview` / `Preview (details)` when the page marks the model Preview; never `Stable` for a Preview model. Embeddings, `multimodalembedding` and Veo follow the Gemini rule; keep a version only when the official name carries one (e.g. `@001`) and report these cases.
- **Limits** (`update-model-limits`): the per-model page, e.g. `https://docs.cloud.google.com/vertex-ai/generative-ai/docs/models/gemini/<model-with-dashes>` ("Token limits": Context window, Maximum output tokens); Claude and others on their partner or Model Garden pages.
- **Pricing** (`update-model-pricing`): `curl -sL https://cloud.google.com/vertex-ai/generative-ai/pricing`; strip `<script>`/`<style>` and tags in Python (raw HTML holds the full tables). Use the first "Standard" table, row `Global`. Columns `<= 200K` / `> 200K` (input and cached input) give the short and long rates; where they differ (Gemini Pro, e.g. 3.1 Pro Preview) the price is conditional on `promptTokens > 200000` (`ifFalse` = `<= 200K`, `ifTrue` = `> 200K`); where they are equal (Flash, Flash-Lite) it stays flat. Gemini Pro's `> 200K` output price differs too. Claude on Vertex: the global table (the "regional" table is +10%); Claude Haiku 5.5 is conditional on `promptTokens > 100000` with Anthropic's rate card (short / long). Gemini 3.x Flash is discounted through 2026-12-31; report the end date and keep the current price. Search / Maps grounding and Veo per-second prices are not per-token. `eol` models are skipped.
- **Training cutoff** (`update-model-status`, `updatedAt`): the Vertex pages state none. Claude: Anthropic `platform.claude.com/docs/en/models/<id>/overview` (reliable knowledge cutoff). Gemini: the Gemini API model page `ai.google.dev/gemini-api/docs/models/<id>` (2.5 family) or the DeepMind model card `deepmind.google/models/model-cards/<id>/` (3.5, 3.8, 4; some cards are PDFs). Checked 2026-12-15: nothing readable for `gemini-3-flash-preview`, `gemini-3.1-flash-lite`, `gemini-3.1-pro-preview`, `gemini-3.5-flash`, the embedding models and Veo.
- **Preview or GA** for the `Stable` / `Preview` displayVersion: the model page above. **Lifecycle** (`update-model-status`): see *Lifecycle* below.

## Lifecycle (`update-model-status`)

Only Google Cloud's own page for the model on Vertex counts, not the vendor's (Anthropic's deprecation of a Claude model does not make its Vertex entry `eos`). Vertex has three lifecycle sources, one per product line, with different vocabularies:

| Product line (source) | Stage in the source | `labels.status` | Dates |
| --- | --- | --- | --- |
| **Gemini, Gemini image / Omni, Veo, embeddings** ([model-versions](https://docs.cloud.google.com/vertex-ai/generative-ai/docs/learn/model-versions)) | Preview (not in the tables; model page) or GA, with a future or no retirement date | `ga` | `endOfService` = "Retirement date" when it is a fixed date |
| | Retirement date in the past, or the model is in the "Retired models" table | `eol` | `endOfService` = that date |
| **Claude and other partner MaaS** (per-model page under `.../partner-models/claude/<model>`, and [Partner model deprecations](https://docs.cloud.google.com/gemini/platform/models/deprecations/partner-models)) | `Launch stage: Generally available` or Preview | `ga` | `endOfService` only for a fixed "Retirement Date" (Haiku 4.5: 2027-02-28) |
| | `Launch stage: Deprecated`, "deprecated as of D and will be shut down on S", "available to existing customers only" | `eos` | `deprecationDate` = D, `endOfService` = S |
| | "was deprecated as of D and shut down on S" (S passed), "no longer available" | `eol` | same |
| **Open models MaaS** (DeepSeek, GLM, gpt-oss, Llama, Qwen, Kimi, MiniMax; [Open model deprecations](https://docs.cloud.google.com/gemini/platform/models/deprecations/open-models)) | not listed | `ga` | none |
| | listed, deprecation date reached ("endpoint stays functional, no new features, new use may be restricted") | `eos` | `deprecationDate` = "Deprecation date", `endOfService` = "Retirement date" |
| | retirement date reached ("endpoint permanently deactivated") | `eol` | same |

- **Gemini has no deprecated stage.** A GA model with a scheduled future retirement (`gemini-2.5-flash-image`: 2027-03-15; `text-embedding-005`: 2027-04-01) stays `ga` and carries `endOfService`; it becomes `eol` on that date. Do not make it `eos` because a replacement is named.
- **Not dates, never written to `endOfService`**: "October 13, 2027 or later", "Not sooner than ...", "No sooner than May 20, 2028", "No retirement date announced". They are minimum-availability commitments. A passed "not sooner than" date does not mean `eol` (`claude-sonnet-5` says "Not sooner than December 24, 2026" and is still Generally available on 2026-12-28).
- **A passed retirement date in a GA table means `eol`** even when the table has not moved the row to "Retired models" yet (`gemini-2.5-pro` / `-flash` / `-flash-lite`, 2026-10-20). Open-model preview "minimum availability of 45 days" is not a schedule.
- Gemini previews: the model page's launch stage, and https://ai.google.dev/gemini-api/docs/deprecations for a preview shutdown date ("No shutdown date announced" = no date, `ga`). That page is the Gemini *Developer API*, not Vertex: for a model on the Vertex versions table the Vertex date wins (`gemini-2.5-pro`: Vertex 2026-10-20, Developer API 2026-12-01). The model-versions page is long: read it past offset 100000, or download it and parse the tables.

## Upstreams

Every `gcp.*` model carries its endpoint location and adapter compatibility in `spec.upstreams[0].extraData`:

```yaml
  upstreams:
    - extraData:
        region: global
        compatible_model_id: gemini-3.5-flash   # only when the adapter does not list the model natively
```

Every `gcp.claude-*` model (any model with `interfaces.anthropicMessages`) also sets `id: <model name>` as the first key of the upstream (`- id: gcp.claude-opus-5@default`). Core refuses `/anthropic/v1/messages` (and Responses) with `503 Upstream is missing required id` when the chosen upstream has no non-blank `id`. The value is a free-form label used in analytics (`upstream_id`); the catalog convention is the model's `name`.

Do not set `endpoint` inside the upstream. Edit only this block when fixing a 404 or an endpoint-location error.

1. Take the upstream ID from `spec.overrideName`.
2. **region**: fetch https://docs.cloud.google.com/gemini-enterprise-agent-platform/resources/locations (sections "Google models" and "Partner models").
   - Listed at the global endpoint: `region: global`.
   - Not listed (e.g. `text-embedding-005`, `textembedding-gecko@003`, `text-multilingual-embedding-002`, `multimodalembedding@001`): `upstreams: []`; the region then comes from the adapter's `DEFAULT_REGION` or an env override.
   - Never invent a region. If the page does not mention the model, say so and ask.
3. **compatible_model_id**: fetch the adapter's supported-models list (link below). A model that needs a mapping also gets the `labels.compatible_model_id` mirror label and a tracking issue in `epam/ai-dial-adapter-vertexai` (`add-model/references/compat-issue.md`); `update-model-compat` removes both once the adapter lists it.
   - `overrideName` listed: omit the field.
   - Not listed: set it to the closest model of the same family that the adapter lists (same vendor and tier: Opus to latest listed Opus, `*-flash-lite` to latest listed flash-lite, embedding to the same embedding line), with the adapter's exact ID including `@date`.
   - Never for Imagen (the APIs differ too much).
   - Known mappings: none as of 2026-12-07. The former ones (`claude-opus-4-6`, `claude-opus-5*`, `claude-sonnet-5*`, `claude-haiku-5-5`, `gemini-3.8-flash`, `gemini-3.5-flash-lite`, `gemini-embedding-2`) became native in adapter 0.42.0 (0.34.0 for `claude-opus-4-6` and `gemini-embedding-2`).
4. Variants sharing an `overrideName` get the same `extraData` as the base.
5. Report per model: the region decision and its source, the `compatible_model_id` chosen and why, and anything unverified.

Gotchas:
- Arrays replace entirely on merge. An env/group override that sets `upstreams` drops the catalog's `extraData`, so overrides must repeat it.
- `region: global` does not provide data residency; `us` / `eu` select multi-region endpoints.
- With several upstreams on one deployment, set `compatible_model_id` on all of them.
- Wrong values fail at runtime (404, endpoint-location errors), not in validation. Re-check the locations page when adding a model.

## Interfaces

`openaiChatCompletions` always (every entry is `{mode: passthrough}`). `openaiEmbeddings` replaces it for embeddings.
- `anthropicMessages`: all `gcp.claude-*` models, per the Vertex adapter README ("Anthropic API Passthrough": the adapter exposes the native Claude API at `/anthropic` for Claude on Vertex). Unverified: the passthrough takes the model name from the request body, so with `compatible_model_id` mappings check that the Vertex name is what reaches the adapter.
- `openaiResponses`: none; the Vertex README does not mention it.
- Gemini, Veo and embeddings: no Responses or Messages support is documented.

## Variants

| Variant | File suffix | `defaults` addition | `capability` | `displayVersion` |
| --- | --- | --- | --- | --- |
| Gemini + Google Search | `-google-search` | `tools: [{type: static_function, static_function: {name: google_search}}]` | unchanged | `Stable (with Google Search Grounding)` |
| Gemini thinking | `-with-thinking` (3.5 Flash uses `-thinking`; new files use `-with-thinking`) | `custom_fields.configuration.thinking: {include_thoughts: true, thinking_budget: -1}` | `reasoning` | `Stable (with thinking)` |

Use `Preview` instead of `Stable` for Preview models. Variants keep the base `displayName`, `overrideName`, `limits`, `pricing`, `upstreams` and `status`. Adding the second file for a Gemini `overrideName` also edits the first: its `displayVersion` changes from absent to `Stable` / `Preview`.

## Adapter facts

Adapters are served by `epam/ai-dial-model-provider` as `/compat/<adapter>`. The adapter repository named below (`adapterRepo`) is where the *Supported models* README tables are read; the facts here were verified against it.

Verified: 2026-11-03 against https://github.com/epam/ai-dial-adapter-vertexai (`development`, README) and https://github.com/epam/ai-dial-adapter-anthropic. Re-check: the supported-models list, the `compatible_model_id` section, and the Gemini configuration options.

- Supported models: https://github.com/epam/ai-dial-adapter-vertexai#supported-models. The adapter serves only its predefined deployment names; others return 404.
- `compatible_model_id` is per upstream (since adapter 0.32.0), must be set on all upstreams, and is ineffective for Imagen. `COMPATIBILITY_MAPPING` is deprecated.
- `extraData.region` and `extraData.project` override `GCP_DEFAULT_REGION` and `GCP_PROJECT_ID`; supported for Gemini 2+ and Anthropic models only.
- Gemini `custom_fields.configuration.thinking`: `include_thoughts`, `thinking_budget` (`-1` is unlimited). `reasoning_effort` maps to `thinking_level` on Gemini 3 and cannot be combined with `thinking_budget`.
- Static tools `google_search` and `code_execution` go in `defaults.tools`; citations come back as attachments.
- Set `max_tokens` in Core `defaults`; the adapter's `CLAUDE_DEFAULT_MAX_TOKENS` is discouraged.
- Claude configuration lives in `aidial-adapter-anthropic`.

## Quirks

- Google embeddings are billed `char_without_whitespace` (see `add-model/references/non-chat.md`).
