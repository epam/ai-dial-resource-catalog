# Field rules (chat models)

Rule: use a value that already exists in the catalog, ordered like the closest sibling. Find the values in use with grep instead of trusting a list.

| Need | Command |
| --- | --- |
| `author` spellings | `grep -h '  author:' catalog/models/* \| sort -u` |
| `iconUrl` per vendor | `grep -H '  iconUrl:' catalog/models/<vendor-sibling>.yaml` |
| `descriptionKeywords` | `grep -h -A12 'descriptionKeywords' catalog/models/* \| grep '^ *-' \| sort \| uniq -c \| sort -rn` |
| `capability`, `modality`, `status` | `grep -h '  capability:\|  modality:\|  status:' catalog/models/* \| sort \| uniq -c` |
| `features`, `defaults` of a vendor | read the sibling |

## Labels

- `adapter`: from the provider file's frontmatter.
- `capability`, `modality`: from the model's input/output modalities and purpose; copy the sibling of the same vendor and tier. `reasoning` is for the reasoning/thinking variants.
- `status`: `ga` for a new model. `eos` / `eol` only when the provider page already says so (`update-model-status`).

## Fields

- **`provider`** (in `spec`, after `author`): the platform that serves the model, from the provider file's `platform` key: `aws`, `gcp`, `azure` or `dial`. Required.
- **`deprecationDate`, `endOfService`** (in `spec`, after `provider`): optional, omitted for a new `ga` model. Add them only when the provider page already announces them (then `status` is `eos` or `eol`); format and rules are in `update-model-status`.
- **`updatedAt`** (in `spec`, after `endOfService`): the provider's published training-data cutoff as an integer, epoch ms at UTC midnight (`2026-06-01` is `1780272000000`). Optional; omit it when the page gives no cutoff and report the model as unverified. Rules are in `update-model-status`.
- **`description`**: the provider's own description, one paragraph, trimmed to purpose and use cases like the siblings. Quote with `"..."` when it contains `: ` or a quote. If the cloud page has only a capability list and no prose (typical for Azure), take the text from the vendor's own model page; if there is none either, keep one factual sentence built from that list and report the description as unverified. Never write marketing text from memory.
- **`iconUrl`**: reuse the vendor's existing file name from a sibling. Icons are not stored in this repo, so never invent a name; for a new vendor look in `static/` of https://github.com/epam/ai-dial-chat-themes. Vendors without an icon omit the key.
- **`descriptionKeywords`**: capability keywords only, from values already in use (`Text Generation`, `Image Recognition`, `Functions`, `Reasoning`, `Video Recognition`, `OCR Extraction`, `Audio Recognition`, `Embedding`, `Google Search Grounding`, `Image Generation`, `Image Editing`, `Video Generation`, `Speech Generation`, `Speech Transcription`, `Text-to-Speech`, `Transcribe`). No cloud, vendor or attachment-type keywords (`AWS`, `Azure`, `GCP`, `DIAL`, `OpenAI`, `PDF Supported`, ...). Mirror `Functions` to `tools_supported`. Use `[]` if none apply.
- **`inputAttachmentTypes`**: only for models that accept files, from the model's input modalities. Use the sibling's exact list. Text-only and embedding models omit it. If the page names modalities but not file types, copy the sibling's list, and report the list as unverified.
- **`features`**: snake_case keys, as the Terraform provider expects. Copy from the same vendor and generation; do not derive from the README, whose `features` example is stale. Finding (2026-11-03): the resolver's Core JSON output keeps these keys unchanged (`tools_supported`), while Core's docs name camelCase (`toolsSupported`); whether Core accepts the snake_case form is unverified.
  - `tools_supported`: tool/function calling listed on the page.
  - `temperature_supported: false` for models that reject a temperature (copy the sibling).
  - `cache_supported` and `auto_caching_supported`: copy the sibling; set only when the page lists prompt caching.
- **`defaults`**: passed through verbatim. `max_tokens` for aws chat models and gcp Claude models (the sibling's value, never above the model's max output), except the `aws.openai.gpt-*` files served by `/compat/openai` that reject it (they use `max_completion_tokens` instead, see `_providers/aws.md`); gcp Gemini files do not set it. Variants add `custom_fields` / `tools` (see the provider file).
- **`limits`**: the keys the sibling uses.
  - `maxPromptTokens` + `maxCompletionTokens` when the page gives separate input and output limits.
  - `maxTotalTokens` when it gives one context window (optionally with `maxCompletionTokens`).
  - Write `128K` as `128000`, `1M` as `1000000`; use exact figures when the page gives them (`1048576`).
  - Values are the provider's official figures, not a catalog cap and not a pricing-tier threshold (such as the 272K price tier for GPT). When the cloud page and the vendor page disagree, use the cloud page and report the difference.
- **`pricing`**: per-token USD strings with `unit: token`; rules and sources in `update-model-pricing`. Chat models need `completion`. Add `cacheRead` / `cacheWrite` only when the provider lists them. If the provider lists a different long-context rate (Haiku 5.5, Gemini Pro, GPT-5.4+), each price is a conditional `{test: {field: promptTokens, operator: ">", value: <threshold>}, ifTrue: <long>, ifFalse: <short>}`; copy it from the sibling and see *Conditional (tiered) pricing* in `update-model-pricing`.
- **Decision models** (Decisions, System One): plugin interfaces instead of `openaiChatCompletions`, no `baseUrl`, `maxPromptTokens` only, `completion: "0"`. Rules in [docs/model-format.md](../../../docs/model-format.md#plugin-interfaces) and the provider file's Interfaces section.
- **`baseUrl`**: the placeholder from the provider file's frontmatter (`http://dial-model-provider/compat/<adapter>`: `bedrock`, `openai`, `vertexai`, `dial`), written exactly as `baseUrl: <url> # placeholder, set per environment`. Consumers replace it. Do not use `endpoint` or `responsesEndpoint`.
- **`interfaces`**: every entry is exactly `{mode: passthrough}`, except the plugin interfaces below.
  - `openaiChatCompletions`: always, for chat and media models.
  - `openaiEmbeddings`: instead of `openaiChatCompletions` for `type: embedding`.
  - `openaiResponses`: only if the model can be called through the Responses API; the provider file's Interfaces section says how to decide. Never for `aws.*` (Bedrock adapter) or `dial.*` models.
  - `anthropicMessages`: only if the model can be called through the Anthropic Messages API; same. Never for `dial.*`.
  - `openaiDecisions`, `typesafeSystemOne`, `geminiDecisions`: not `{mode: passthrough}` but `{baseUrl: dial-plugin://model-provider-<adapter>}` (plugin interfaces, see above and the provider file). `openaiDecisions` adds `features: {autoCachingSupported: true}`.
- **`userRoles`, `defaultHeaders`, `interceptors`**: always the empty values from the skeleton; consumer repos fill them.
- Quote values YAML would read as numbers or dates.
