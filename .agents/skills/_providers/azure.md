---
prefix: azure
platform: azure
provider: azure-openai
adapter: openai
baseUrl: http://dial-model-provider/compat/openai
upstreams: none
adapterRepo: epam/ai-dial-adapter-openai
issueRepo: epam/ai-dial-model-provider
---

# Azure OpenAI / Foundry (`azure.*`)

Read by `add-model` and the `update-model-*` skills. The frontmatter above is machine-read by `scripts/validate.py`.

## Identity

- `name` = `azure.<model>`, never with a version date (`azure.gpt-5.4`, not `azure.gpt-5.4-2026-03-05`). The date lives only in `displayVersion`. Variants append their suffix to the dateless name (`azure.gpt-5.6-sol-reasoning`).
- `overrideName` = the Azure deployment name, also without the date (`gpt-5.4`). The Foundry deployments behind the model-provider are undated, so a dated `overrideName` returns `DeploymentNotFound`.
- `author`: `OpenAI` for GPT, o-series, Sora, Whisper and gpt-image models.
- `upstreams: []`.
- Examples (as of 2026-11-03): `azure.gpt-6.1-sol`, `azure.gpt-4.1`.

## Sources

- **Catalog**: `https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure` (large; if the fetch is truncated, re-fetch with `offset`; a fixed offset goes stale when the page changes). Entries look like `gpt-4.1` (2025-04-14); the parenthesised value is the version. Gives name, version, context window, max output, modalities, capabilities.
- **Naming** (`update-model-naming`): `displayVersion` is the version exactly as listed (`2025-04-14`, `001`); quote it. Azure lists models by lowercase id; the repo style is `GPT-4.1`, `GPT-5 mini`, `GPT Image 1.5`. A case-only difference is never a reason to change `displayName`.
- **Limits** (`update-model-limits`): the catalog page above lists per model "Context", "Input" and "Output" tokens (e.g. `1,050,000 Input: 922,000 Output: 128,000`). Match the exact version row. Use input/output for `maxPromptTokens` / `maxCompletionTokens`.
- **Pricing** (`update-model-pricing`): `https://prices.azure.com/api/retail/prices` with `$filter=productName eq 'Azure OpenAI GPT5' and armRegionName eq 'eastus2'` (follow `NextPageLink`; URL-encode with `curl -G --data-urlencode`). Query every `Azure OpenAI GPT<N>` product the catalog uses (GPT-6.x is `GPT6`). Use meters ending `Gl 1M Tokens`, standard (`Std`; not `PP`, `Fl`, `Batch`). Meter keys: `inp` prompt, `opt` completion, `cd inp` cache read, `Cd Wr` cache write. Short context is the meter without `longco` (or `ShortCo`); the same model's `longco` (`LongCo`) meters are the long-context rates. When a model has `longco` meters, its price is conditional on `promptTokens > 272000` (`ifFalse` = short, `ifTrue` = long, per field). The threshold is OpenAI's (the OpenAI pricing page's "Short: ≤272K / Long: >272K input tokens" toggle; Microsoft states Azure uses the same threshold as OpenAI; the Azure price page shows it for GPT-5.4). Models with no `longco` meter (GPT-5.4 mini/nano, GPT-5 / 5.1 / 5.2 / 5.3 / codex, GPT-4.x) stay flat. Anthropic's Haiku 5.5 on Foundry: see the Claude line under *Interfaces*.
- **Training cutoff** (`update-model-status`, `updatedAt`): the "Training data" column of https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure (empty for the codex, transcribe and deep-research rows on 2026-12-15); then the vendor's own page: Anthropic `platform.claude.com/docs/en/models/<id>/overview` (reliable knowledge cutoff), OpenAI `developers.openai.com/api/docs/models/<id>`, xAI `docs.x.ai`. No published cutoff found for DeepSeek, Kimi, Grok 4.1 fast, gpt-image, sora, tts, whisper or gpt-4o-mini-tts.
- **Lifecycle** (`update-model-status`): `https://learn.microsoft.com/en-us/azure/foundry/openai/concepts/model-retirement-schedule`. "Deprecated" means `eos`; a Deprecated row whose retirement date has passed is `eol`, and the retirement date is `endOfService` (it moves: `tts`, `tts-hd` and `whisper` listed 2026-12-15 in the catalog but 2027-01-20 / 2027-02-26 on the page). Preview aliases (e.g. `gpt-chat-latest`) have per-version dates; the alias is `eol` only when every version is retired.

## Upstreams

None. `upstreams: []`. The upstream endpoint is consumer-owned. The adapter has no `compatible_model_id` mapping, so the label and issue flow (`add-model/references/compat-issue.md`) does not apply to `azure.*`; `adapterRepo` is for reference.

## Interfaces

`openaiChatCompletions` always (every entry is `{mode: passthrough}`). `openaiEmbeddings` replaces it for embeddings.
- `openaiResponses`: the model is on Microsoft's Responses API list (https://learn.microsoft.com/en-us/azure/foundry/openai/how-to/responses#supported-models, as of 2026-11-03: GPT-4.1 family, gpt-4o 2024-11-20, GPT-5 to 5.6 families, GPT-6.1, gpt-chat-latest, o1, o3-mini, o3-pro). The `-reasoning` variants need it too, because `custom_fields.configuration.reasoning` only works through a Responses upstream. Not on the list: transcribe, TTS, whisper, Sora, embeddings, `gpt-audio`; image models and `o3-deep-research` are unverified.
- `anthropicMessages`: Claude on Foundry (`azure.claude-*`), served by the OpenAI adapter's Anthropic Messages support (README "Anthropic Messages API"). Claude files: `name` = `azure.<overrideName>`, `overrideName` = the Foundry deployment/model name (`claude-opus-5-5`), `author: Anthropic`, no `displayVersion` (Foundry's "2" is the hosting version), `defaults.max_tokens` set (adapter README recommends it), `upstreams: []`. Limits and lifecycle: `https://learn.microsoft.com/azure/foundry/foundry-models/concepts/claude-models`; `endOfService` from `az cognitiveservices model list -l <region>` (`model.deprecation.inference`, Azure-hosted version 2). Pricing is Anthropic's rate card (https://platform.claude.com/docs/en/about-claude/pricing; Azure bills it as CCU). Haiku 5.5 is the only Claude model with a long-context rate, so `azure.claude-haiku-5-5` is conditional on `promptTokens > 100000` (short / long from the card); the other Claude files stay flat.
- `openaiDecisions`: **the rule for Azure OpenAI Decisions API.** Add it to the existing file of every model that the Azure catalog (the *Capabilities* column of https://learn.microsoft.com/en-us/azure/foundry/foundry-models/concepts/models-sold-directly-by-azure) lists with "Decisions API". Do not create a variant file: the API bills the model's own input price and reports no completion tokens, so `limits`, `pricing`, `status` and the dates stay the file's own. The entry is `openaiDecisions: {baseUrl: dial-plugin://model-provider-openai, features: {autoCachingSupported: true}}` (no `mode`; the Decisions API has prompt caching, see https://developers.openai.com/api/docs/guides/decisions); the file keeps `openaiChatCompletions` and its `baseUrl`. `dial.*` twins never get it. As of 2026-12-22 only `gpt-6-luna` is listed (the OpenAI guide calls it "the only currently supported model"); re-check the catalog column when adding a GPT-6 model.
- `typesafeSystemOne`: the Microsoft decision models on Foundry (`azure.decision-1.1`, deployment `Microsoft-Decision-1.1`, endpoint `<resource>/providers/microsoft/v1/systemone`). They are plugin-only models (see *Decision models*) and carry `typesafeSystemOne: {baseUrl: dial-plugin://model-provider-openai}`.
- Every model keeps `openaiChatCompletions`, including the Responses-only ones (GPT-5.x codex, `o3-pro`): this is a catalog rule, decided by the maintainer, even though Microsoft lists no Chat Completions for them.

## Variants

| Variant | File suffix | `defaults` addition | `capability` | `displayVersion` |
| --- | --- | --- | --- | --- |
| GPT reasoning | `-reasoning` | `custom_fields.configuration.reasoning: {effort: medium, summary: auto}` | `reasoning` | `<date> (reasoning)` |
| GPT web search | `-with-web-search` | `tools: [{type: static_function, static_function: {name: web_search}}]` | unchanged | `<date> (with web search)` |

Variants keep the base `displayName`, `overrideName`, `limits`, `pricing` and `status`.

## Decision models

`azure.decision-1.1` (Microsoft-Decision-1.1, TypeSafe System One API) is the template; the shape is in [docs/model-format.md](../../../docs/model-format.md#plugin-interfaces).
- Identity: `name` = `azure.<overrideName>`; `overrideName` is the deployment name the plugin sends as `model` (the Learn page: the request's `model` is the deployment name; the default deployment name used here is `decision-1.1`). `author: Microsoft`, no `displayVersion` (Foundry's "1" is the hosting version), no `iconUrl` (chat-themes has no Microsoft icon), `labels.adapter: openai`, `upstreams: []`.
- Only plugin interfaces, so no `baseUrl` and no `openaiChatCompletions`. `type: chat`.
- Sources: model page https://learn.microsoft.com/en-us/azure/foundry/foundry-models/how-to/use-foundry-models-microsoft-decision (description, inputs: text, JSON, images, GA) and the catalog page above (inputs "up to 32K tokens" gives `limits.maxPromptTokens: 32000`; the model generates no output, so no `maxCompletionTokens`).
- Pricing: the retail API, `productName eq 'Microsoft Decision Models'`, meter `Decision 1.1 Gl 1M Tokens` (Global Standard; `DZ` is Data Zone) gives `prompt`; output tokens are not charged, so `completion: "0"`. No cache prices.
- No training cutoff and no lifecycle dates are published (2026-12-22): omit `updatedAt` and the dates.

## Adapter facts

Adapters are served by `epam/ai-dial-model-provider` as `/compat/<adapter>`. The adapter repository named below (`adapterRepo`) is where the *Supported models* README tables are read; the facts here were verified against it.

Verified: 2026-11-03 against https://github.com/epam/ai-dial-adapter-openai (`development`, README). Re-check: the "Configuring the upstream model name" table, the `*_DEPLOYMENTS` environment variables, and the "Configurable models" section.

- `overrideName` replaces the upstream model name for every adapter endpoint, and the README recommends always setting it.
- Reasoning: for models on the Responses API, `custom_fields.configuration.reasoning` is passed to the Responses API as `reasoning`. The schema is open. Not all models support it.
- Deployment IDs must be registered in adapter environment variables (`DALLE3_DEPLOYMENTS`, `GPT_IMAGE_1_DEPLOYMENTS`, `MISTRAL_DEPLOYMENTS`, `GPT4O_DEPLOYMENTS`, `VLLM_DEPLOYMENTS`, ...); unlisted IDs are treated as plain chat or embedding. This is a consumer-side concern; the catalog cannot fix it.
- Claude configuration is documented in `ai-dial-adapter-anthropic`.

## Quirks

None recorded.
