---
prefix: aws
platform: aws
provider: aws-bedrock
adapter: bedrock
baseUrl: http://dial-model-provider/compat/bedrock
altBaseUrls:
  http://dial-model-provider/compat/openai: openai
upstreams: aws-compat
adapterRepo: epam/ai-dial-adapter-bedrock
issueRepo: epam/ai-dial-model-provider
---

# AWS Bedrock (`aws.*`)

Read by `add-model` and the `update-model-*` skills. The frontmatter above is machine-read by `scripts/validate.py`; keep it valid YAML.

## Identity

- `overrideName` = the Bedrock ID from the model card, in this order of preference: (1) the *global* inference ID (`global.<id>`); (2) only when the model has no global ID, the **Bedrock Mantle** model ID, if the card's "APIs supported" / endpoint rows list `bedrock-mantle` for it; (3) the *region* ID (the bare ID, in-region inference), only if the card's regional availability table shows In-Region support in the regions in use; (4) otherwise the *geo* ID (`us.` / `eu.` / `apac.`). A bare ID on a Geo-only model (In-Region not supported anywhere, e.g. `mistral.pixtral-large-2502-v1:0`) fails with "Invocation of model ID ... with on-demand throughput isn't supported"; its `overrideName` is the geo ID (`us.mistral.pixtral-large-2502-v1:0`). Mantle is in-Region only, so it never replaces a global ID. A model whose card shows `bedrock-runtime` not supported (Mantle-only) is not served by the Bedrock adapter at all: see "Mantle-only models" under Bedrock Mantle. This rule applies to **new models only**; existing files are not migrated without approval (see Quirks).
- `name` = `aws.<vendor>.<model>`: the Bedrock model ID without any `global.` / geo prefix, so it is the same whichever form `overrideName` takes. A trailing `-v1:0` is inconsistent in legacy names; for a new model keep the ID as the card writes it. Existing names are never renamed.
- **Runtime and Mantle IDs of one model can differ.** Take the ID from the card's Programmatic Access row of the endpoint the model is served through: `bedrock-runtime` row for the Bedrock adapter, `bedrock-mantle` row for a `/compat/openai` Mantle upstream. Examples: Qwen3 runtime `qwen.qwen3-32b-v1:0` vs Mantle `qwen.qwen3-32b`; runtime `qwen.qwen3-next-80b-a3b` vs Mantle `qwen.qwen3-next-80b-a3b-instruct`; runtime `qwen.qwen3-vl-235b-a22b` vs Mantle `...-instruct`. A Mantle ID on the Bedrock adapter fails with "The provided model identifier is invalid".
- **Check In-Region support in the region the adapter really uses** (`AWS_DEFAULT_REGION`, or `extraData.region` in the upstream; not set in the catalog). Example: runtime `qwen.qwen3-235b-a22b-2507-v1:0` has In-Region in us-east-2 and us-west-2 but not in us-east-1, so it fails if the adapter runs in us-east-1; fix it with `extraData.region: us-east-2` in the upstream (Upstreams, step 6), or use the Mantle route (us-east-1 is listed there).
- `labels.data_retention: required` when the card has a "Data Retention" section (checked 2026-12-09 on all 127 cards: only Fable 5 / 5.1 / 5.2 and Mythos 5 / 5.1 / 5.2; Opus 5.6 added it on 2026-12-23, its Sonnet 5.6 sibling has none). The mode goes in a comment: `aws_review` for Fable and Opus 5.6, `aws_review` or `provider_data_share` for Mythos 5.1 / 5.2, `provider_data_share` for Mythos 5. Daybreak and every other card have no such section. See `docs/model-format.md`.
- `description`: the model card has only a short blurb. For Claude models, the fuller text (use-case paragraphs) is on Anthropic's model page; prefer it, as the siblings do, and report the source. For every other vendor the card's first sentence(s) are the source; read the vendor's page only when the card has no description at all. A one-sentence description is fine: report it as *thin*, do not pad it from memory.
- `author`: the model developer, not AWS. Use a spelling already in the catalog (`grep -h '  author:' catalog/models/* | sort -u`).
- Examples (as of 2026-11-03): `aws.anthropic.claude-opus-5-5`, `aws.deepseek.v3.2`, `aws.openai.gpt-6.1-sol`.

## ai-dial-model-provider (the single adapter service)

https://github.com/epam/ai-dial-model-provider is one service that serves all four adapters under `/compat/<adapter>/`: Bedrock models use `http://dial-model-provider/compat/bedrock` (`/compat/openai` for Azure/OpenAI, `/compat/vertexai` for GCP, `/compat/dial` for `dial.*`). The prefix names the adapter, not the cloud. Its README only maps endpoints (`http://adapter-bedrock:5000/...` -> `http://model-provider:5000/compat/bedrock/...`); model lists and per-deployment settings are still read from each adapter's README (`adapterRepo`).

Consequences for the catalog: every model's `baseUrl` placeholder is the model-provider URL (`http://dial-model-provider/compat/bedrock` is the default here; `altBaseUrls` lists `/compat/openai` for the AWS models the OpenAI adapter serves; `scripts/validate.py` expects `labels.adapter` to equal the adapter named in the URL). New issues go to `issueRepo` (`epam/ai-dial-model-provider`), not to the adapter repos.

- **OpenAI models on Bedrock (GPT-5.x, GPT-6.x, Daybreak)** use `http://dial-model-provider/compat/openai` with `labels.adapter: openai` and `upstreams: []`, because the README says "OpenAI models hosted on AWS Bedrock are served by `/compat/openai`". The Bedrock adapter lists only the four gpt-oss models, so `compatible_model_id` does not apply. The OpenAI adapter reaches Bedrock when the consumer's upstream endpoint is `https://bedrock-mantle.<region>.api.aws/...` (mantle client) or `https://bedrock-runtime.<region>.amazonaws.com/...` (runtime client); that endpoint is consumer-owned. Verified 2026-11-25 against `ai-dial-model-provider` `development` (`openai/utils/parsers.py`, `bedrock/deployments.py`). Unverified: that these models run end to end; existing `aws.openai.gpt-oss-*` files still use `/compat/bedrock` (the Bedrock adapter lists them natively).
- **`defaults.max_completion_tokens`, not `max_tokens`, on these ten `aws.openai.gpt-*` files:** `gpt-5.6-luna`, `gpt-5.6-sol`, `gpt-5.6-terra`, `gpt-6-astra`, `gpt-6-luna`, `gpt-6-sol`, `gpt-6.1-sol`, `gpt-6.1-terra`, `gpt-6.2-astra`, `gpt-6.2-sol`. They reject `max_tokens` ("Unsupported parameter: 'max_tokens' is not supported with this model"), and DIAL Core adds whatever is in `defaults` to every request, so the default is `max_completion_tokens: 16000` (checked against a live deployment on 2026-12-09: with `max_tokens` they fail, without it they work; the replacement itself was not yet run). Not changed and not verified: `gpt-5.4`, `gpt-5.5`, `gpt-5.6-cyber`, `gpt-daybreak-blue-5.6-sol` (the last two are gated and were unreachable when checked) and the `gpt-oss-*` files (Bedrock adapter) still set `max_tokens: 16000`.
- **How the provider tells AWS from Azure:** only by the upstream endpoint URL that DIAL Core forwards per request (`get_upstream_endpoint(request_headers)`), never by `baseUrl` or the model. `_parse_endpoint` matches `bedrock-mantle.<region>.api.aws` (mantle client), `bedrock-runtime.<region>.amazonaws.com` (runtime client; API key is a Bedrock token from AWS credentials unless `api_key` is set), `<host>/openai/deployments/<id>` (Azure), otherwise a plain OpenAI base URL. `overrideName` is sent upstream as the model name. Each `/compat/openai` file therefore carries `upstreams: [{endpoint: https://bedrock-runtime.us-east-1.amazonaws.com/openai/v1/chat/completions}]` (the validator requires exactly this shape for `labels.adapter: openai`, or the `bedrock-mantle` shape under "Mantle-only models"). There is no global hostname: "global" is the model ID (`global.openai.<id>` = `overrideName`), called through any `bedrock-runtime.{region}.amazonaws.com/openai/v1` region where the card lists Global; Mantle has no cross-Region inference. `us-east-1` is listed for Global on all 14 cards (checked 2026-11-25) and is only a default: the resolver replaces arrays, so a consumer overlay that sets another region or a `key` must repeat the whole upstream, and with no `key` the provider signs with its AWS credentials. An Azure URL would send the request to Azure under the AWS name.
- `/compat/bedrock` serves all other files (Claude, Mistral, Kimi, Qwen, Nova, Palmyra, Grok 4.6 / 4.7). Mantle-only models are not served by the Bedrock adapter: Gemma 4 and Grok 4.3 use `/compat/openai` with a `bedrock-mantle` upstream (see "Mantle-only models"); Claude Mythos 5 cannot be served (Messages API only). Qwen3 is not Mantle-only: the cards list `bedrock-runtime` too, so the four affected files (`qwen3-32b`, `qwen3-235b-a22b-2507`, `qwen3-next-80b-a3b-instruct`, `qwen3-vl-235b-a22b-instruct`) stay on `/compat/bedrock` with the **bedrock-runtime** IDs as `overrideName` (`qwen.qwen3-32b-v1:0`, `qwen.qwen3-235b-a22b-2507-v1:0`, `qwen.qwen3-next-80b-a3b`, `qwen.qwen3-vl-235b-a22b`); their Mantle IDs failed with "identifier is invalid" (live deployment, 2026-12-09). On a live deployment (2026-12-09) the runtime IDs of `qwen3-32b`, `qwen3-next-80b-a3b-instruct` and `qwen3-vl-235b-a22b-instruct` did not fail; `qwen3-235b-a22b-2507` did, because runtime In-Region is missing in us-east-1, and works with `extraData.region: us-east-2` (checked on a live deployment). `qwen3-coder-next` already has the same ID on both endpoints. The Bedrock adapter README did not list Qwen, Gemma, Grok or Writer on 2026-12-09; on `development` (merged 2026-12-10, after adapter 0.47.0 and model-provider 0.2.0 of 2026-12-09) it lists the Qwen3, Grok 4.6 / 4.7, Writer, Kimi and Mistral files above under their runtime IDs, so they keep `compatible_model_id` until the next release lists them; Gemma 4 is Mantle-only and not served by the Bedrock adapter.
- The "never `openaiResponses` on `aws.*`" rule below comes from the Bedrock adapter; the OpenAI adapter has a Responses endpoint, so for `/compat/openai` models it is an open question.

## Sources

- **Catalog and model card.** `https://docs.aws.amazon.com/bedrock/latest/userguide/model-cards.html` lists display names and links every card. **Take the card URL from that index, do not build it**: the pattern `model-card-<vendor>-<model-with-dashes>.html` doubles the vendor when the model ID starts with it (`model-card-nvidia-nvidia-nemotron-nano-9b-v2.html`), and a wrong URL does not 404, it returns a stub that WebFetch reads as "only the title". A card carries:
  - *Model Details*: description paragraph, launch date, lifecycle, context window, max output tokens, reasoning;
  - *Input / Output Modalities*: decides `modality`, `inputAttachmentTypes`, `capability`;
  - *Capabilities and Features*: tool calling, prompt caching;
  - *Programmatic Access*: model ID, geo ID, global ID;
  - *Pricing*: often only a link.
- **Naming** (`update-model-naming`): the card title is `displayName`. `displayVersion` is the version exactly as the catalog shows it; do not reformat.
- **Limits** (`update-model-limits`): the model card's *Model Details*: "Context window" and "Max output tokens".
- **Pricing** (`update-model-pricing`): public price lists, no auth.
  - `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonBedrock/current/index.json` (~18 MB; first-party and open models; prices per 1K tokens, multiply by 1000).
  - `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonBedrockFoundationModels/current/index.json` (~10 MB; Claude and other marketplace models; per 1M tokens).
  - Filter `regionCode == us-east-1`. Duplicate rows for one model are standard vs batch/flex: take the higher. For Claude take the row described as "Global" (the "Regional" row is +10%).
  - Long-context rows: Claude Haiku 5.5 has `..._long_ctx_global_standard` usage types ("Standard, Long Context, Global") next to the `..._global_standard` ones. Short rows (input $0.10, output $0.50, cache read $0.01, 5-minute cache write $0.125 per 1M) and long rows (0.50 / 2.50 / 0.05 / 0.625) make the price conditional on `promptTokens > 100000`. Skip the `1h TTL` write rows. No other Claude model in the catalog has long-context rows.
  - OpenAI first-party models: on 2026-12-15 the Foundation Models list has them (`model` = "OpenAI GPT-5.5", us-east-1), but a row can disagree with the card: its `global_standard` rows for `gpt-5.6-sol` read 5 / 10 and 30 / 45 while the card's Global CRIS row says 4 / 8 and 20 / 30 (the catalog follows the card). The card's Pricing section stays the authority for these: table "Standard ... short context", row "Global CRIS (bedrock-runtime)" (a "long context" table makes the price conditional on `promptTokens > 272000`, like Azure). US CRIS and bedrock-mantle in-Region rows are +10%; Ultrafast is 6x and ignored.
  - Row shape (checked 2026-12-15; `update-model-pricing/scripts/price.py aws` relies on it): the model ID is in the usage type of newer rows (`USE1-<vendor.model>-mantle-input-tokens-global-standard`) or in `model`; older rows only have a display name (`Claude Haiku 4.5`, `OpenAI GPT-5.5`, `Llama 3 70B`). `usagetype` ends in `global`, `geo`, `mantle` or nothing (regional); `service_tier` / the usage type name `standard`, `priority`, `flex`, `batch`, `ultrafast`; `long_ctx` marks the long-context rate; `1h` the one-hour cache write. A file's route decides which row applies: `global.` ID = global row, `us.` ID = geo (the regional price), bare ID = regional (else Mantle), `bedrock-mantle` upstream = Mantle row. Not in the lists as of 2026-12-15: Nova 2 Lite, Titan, Pixtral Large, Kimi K3.1, Qwen3 Next 80B and Qwen3 VL 235B (by these names).
- **Training cutoff** (`update-model-status`, `updatedAt`): the card's "Knowledge cutoff: Mon YYYY" line when it has one (about a third of the cards, e.g. Llama, Nova, Claude); otherwise the vendor's own page: Anthropic `platform.claude.com/docs/en/models/<id>/overview` ("Reliable knowledge cutoff"), OpenAI `developers.openai.com/api/docs/models/<id>`, xAI `docs.x.ai/docs/models`, Google's Gemma model card. Checked 2026-12-15: no published cutoff for Titan, Cohere, Kimi, MiniMax, Mistral, Qwen, Palmyra, GLM or gpt-oss-safeguard. A pretraining-only cutoff (Nemotron) is not used; a model with separate pre- and post-training cutoffs is skipped.
- **Lifecycle** (`update-model-status`): the model card is the source (see *Lifecycle* below); `https://docs.aws.amazon.com/bedrock/latest/userguide/model-lifecycle-legacy.html` (models launched before 2026-09-07) and `model-lifecycle.html` (after) define the states and list scheduled EOL dates, but the page tables are incomplete.

## Lifecycle (`update-model-status`)

Only Amazon Bedrock's own state counts. AWS says so on both lifecycle pages: "Model lifecycle dates are specific to Amazon Bedrock and may differ from dates published by model providers (such as Anthropic or Cohere). For Amazon Bedrock usage, only the dates on the model card apply." A model the vendor deprecated can still be Active on Bedrock, and the other way round.

| Bedrock state (card field `Model lifecycle`, API `modelLifecycle`) | `labels.status` | Meaning |
| --- | --- | --- |
| `Active` | `ga` | Offered; new customers can adopt it. |
| `Legacy`, including the "public extended access" part of the Legacy period | `eos` | Scheduled for retirement. New customers can't adopt it, existing ones may lose access after 15 days of inactivity, no new Provisioned Throughput or fine-tuning. Extended access only means the provider may raise the price; it is not a separate state. |
| `EOL` (card: `EOL: YYYY-MM-DD`), or the EOL date has passed | `eol` | Removed from the Regions, requests fail. |

- **The card decides, the page tables only cross-check.** `model-lifecycle-legacy.html` lists only some Legacy models: on 2026-12-28 it omitted Kimi K2.5, Kimi K3, GLM 5 and Ministral 3 3B / 8B / 14B, whose cards say `Model lifecycle: Legacy`. Read the card of every model (`model-card-<vendor>-<model>.html`); the card's `Model lifecycle` line is the stage. A model absent from the page tables is not thereby Active.
- **Dates**: `deprecationDate` = the card's `Legacy date` (the Legacy table's "Legacy date" when an older card has none); `endOfService` = the card's `Model EOL date`. The "Public extended access start date" is not stored.
- **These are not dates** and are never written to `endOfService`: `EOL no sooner than: <date>` (a minimum-availability promise, not a schedule), `Model EOL date: N/A`, `Not announced`, `No sooner than 4/8/2026`. A card that shows only these is `Active`, so `ga` with no dates. New-policy cards (launched on or after 2026-09-07) show the Legacy period instead (`6 months`, `45 days`).
- **Regions**: dates differ by Region. The card or table gives the main date and notes exceptions in parentheses (`April 8, 2027 (April 27, 2027 in AWS GovCloud (US))`); use the commercial us-east-1 / us-east-2 / us-west-2 date and mention a difference in the report. Marengo 3.0 style cards ("Legacy in ap-northeast-2; Active in other Regions") are `ga` for the regions the catalog uses.
- OpenAI models on Bedrock (`gpt-5.x`, `gpt-6.x`) follow OpenAI's own deprecation terms, but the card still shows `Model lifecycle: Active` and `Model EOL date: Not announced`; that is `ga` and no date until the card changes.
- One card can cover several files (variants, `global.` / `us.` IDs): match by the model ID in the card's Programmatic Access table, with the geo prefix removed.

## What to add (user decisions, 2026-11-24)

- **Do not add `eos` / `eol` models.** If the card or `model-lifecycle-legacy.html` says Legacy or EOL, skip the model and report it (existing files keep their `eos` status).
- **Do add** Preview models (Mythos) and restricted-access models (Daybreak Red/Blue GPT-5.6); say in the report that access is gated.
- **Do not add** a model without a published price (GLM 5.3 waited for one; add it once a price exists), or models the adapter cannot serve: image/video/audio generation, speech input (Voxtral), rerank, and embeddings that are Invoke or async-invoke only (Cohere Embed v4, Nova Multimodal Embeddings, Marengo).
- **Fable 5** is intentionally not in the catalog; do not add it unless asked.
- A file name is never changed after creation, so `name` can differ from the current Bedrock ID: the four Qwen3 files are named after the Mantle IDs but serve the runtime IDs (e.g. `aws.qwen.qwen3-next-80b-a3b-instruct` serves `qwen.qwen3-next-80b-a3b`).
- Cards that show only In-Region rows: Global price = In-Region / 1.1 (state it in the report). A card without max output tokens gets no `maxCompletionTokens`.

## Upstreams

`upstreams: []` for models the Bedrock adapter lists natively. For models it does not list (newer Claude, `deepseek.v3.2`), set on every upstream:

```yaml
  upstreams:
    - extraData:
        compatible_model_id: anthropic.claude-opus-4-6-v1   # a Bedrock ID the adapter lists, no geo prefix
```

1. Open the adapter's *Supported models* table (link below). If the `overrideName` (minus geo prefix) is listed, use `upstreams: []` and no label. Otherwise set the mapping below, add the `labels.compatible_model_id` mirror label, and offer a tracking issue in `epam/ai-dial-adapter-bedrock`: see `add-model/references/compat-issue.md`. `update-model-compat` removes both once the adapter lists the model.
2. Otherwise pick the closest listed model of the same vendor, family and tier, with the adapter's exact deployment name. Copy from the closest sibling file when it has the same shape.
3. If there is no listed model of the same vendor, the model most likely supports the Converse API. Verify that in the Bedrock documentation (https://docs.aws.amazon.com/bedrock/latest/userguide/conversation-inference-supported-models-features.html, and the model card); if it does, set `compatible_model_id: amazon.nova-pro-v1:0`. If it does not, report the model as unverified and do not guess.
   `compatible_model_id` must name a listed model of the **same author and vendor** (OpenAI model -> `openai.gpt-oss-120b-1:0`, Mistral -> `mistral.devstral-2-123b`, Kimi -> `moonshotai.kimi-k2.5`, Claude -> the closest listed `anthropic.*`). Only a vendor with no listed model (as of 2026-11-24: Qwen, Google, Writer, xAI) falls back to `amazon.nova-pro-v1:0`, and only for a model the card lists on `bedrock-runtime`. A Mantle-only model gets no `compatible_model_id`: the Bedrock adapter calls `bedrock-runtime`, where its Mantle ID does not exist (`identifier is invalid`; Gemma 4 and Grok 4.3, live deployment, 2026-12-09). Use the Mantle route below. Existing Devstral, Kimi K2.5, GLM 5 and gpt-oss-120b files still use `amazon.nova-pro-v1:0`; do not change them unless asked.
4. Not usable for models with a different API (the adapter README says so for Stability image models).
5. Do not set `endpoint` inside an upstream. Variants sharing one `overrideName` get the same `extraData`.
6. `extraData.region` (next to `compatible_model_id`; per the adapter README it overrides `AWS_DEFAULT_REGION`) only when the card shows In-Region support for the model in some regions but not in the adapter's default one. The adapter's default region is not recorded in this repo; it is inferred to be us-east-1 (models with In-Region there work, `qwen.qwen3-235b-a22b-2507-v1:0` does not). Today only `aws.qwen.qwen3-235b-a22b-2507` sets it (`us-east-2`, which the card lists In-Region; cross-region calls need access and IAM in that region). Variants sharing the `overrideName` get the same region.

## Interfaces

`openaiChatCompletions` always (every entry is `{mode: passthrough}`). `openaiEmbeddings` replaces it for embeddings. Add:
- `anthropicMessages`: Claude models whose Bedrock model card lists the **Messages API** (as of 2026-11-03: Fable 5, Opus 5 / 5.5 / 4.8 / 4.7, Sonnet 5 / 5.5, Haiku 5.5, Haiku 4.5; on 2026-12-23 also Opus 5.6 and Sonnet 5.6). Cards for Opus 4.6, Sonnet 4.5, Sonnet 4 and Opus 4.1 list only Converse and Invoke, and the adapter documents no per-model limit: unverified, so they get no key. Sonnet 4.6 is the exception: its card lists only Converse and Invoke, but `anthropicMessages` is set and works on a live deployment (confirmed 2026-12-21). Without the key Core answers `Anthropic messages not supported for this deployment type`.
- `openaiResponses`: **never** for `aws.*` models. The Bedrock adapter (`/compat/bedrock`) documents no Responses API support, and OpenAI models via Bedrock (`aws.openai.gpt-oss-*`, `gpt-oss-safeguard-*`) must keep only `openaiChatCompletions`, even though the model card lists Responses for bedrock-mantle (the four files omit it). Do not add it to a new `aws.openai.*` file, and do not re-add it when a card or audit shows Responses on Mantle. Revisit only if the adapter README starts listing Responses support.

Check the model card's "APIs supported" and the adapter READMEs again for each new model.

## Bedrock Mantle

Verified: 2026-11-03 against the AWS Bedrock user guide (endpoints, model cards), https://github.com/epam/ai-dial-adapter-bedrock and https://github.com/epam/ai-dial-adapter-anthropic (`development`). Re-check: the card's `bedrock-mantle` row, the adapter's mantle rows, and the Claude client option.

- Mantle is the endpoint `bedrock-mantle.{region}.api.aws`. It serves Chat Completions, Responses and Messages, and has no Converse or Invoke. AWS says it runs the same engine as `bedrock-runtime`. Mantle IDs are plain: no `global.` / geo prefix, and no date suffix for Claude (`anthropic.claude-opus-5`, `anthropic.claude-haiku-4-5`, `openai.gpt-oss-120b`, while runtime is `openai.gpt-oss-120b-1:0`).
- Mantle is in-Region only. Availability differs per model (Opus 5 and Sonnet 5: 5 regions; Fable 5: us-east-1 only), so check the card's regions.
- How to decide: use Mantle only for a model with no global inference ID, and only when the model card's "APIs supported" / endpoint rows show `bedrock-mantle` as supported. A model that has a global ID keeps it. A model whose card says N for Mantle has no Mantle ID.
- As of 2026-11-03 the cards list Mantle for: all `anthropic.claude-*` from Fable 5, Opus 4.7+, Sonnet 5+, Haiku 4.5+ (Messages API only); the four `gpt-oss*` models (the card lists Responses and Chat Completions, but the catalog keeps only Chat Completions, see Interfaces); and the open-weight models whose `overrideName` is already the plain ID (DeepSeek V3.2, MiniMax M2.x, Devstral 2, Kimi K2.5, Nemotron, GLM). Not on Mantle: Nova, Titan, Cohere embeddings, DeepSeek R1, Llama, Opus 4.1 / 4.6, Sonnet 4 / 4.5 / 4.6.
- The Bedrock adapter selects the Claude client with env `AWS_CLAUDE_DEFAULT_CLIENT` (`legacy` default, `mantle`, `converse`); a per-upstream `extraData.claude_client: "mantle"` overrides it. Mantle needs the `bedrock-mantle:CountTokens` IAM permission. There is no such switch for non-Claude models. unverified: whether the catalog should set `claude_client` or leave it to the consumer environment.
- The adapter's supported-models table lists the Mantle deployment names of the current Claude models (Opus, Sonnet and Haiku 5.5 since adapter 0.46.0, 2026-11-05), so those files need no mapping. For a Mantle model that is not in the table, `compatible_model_id` does not help: it does not work for non-Claude models (live deployment, 2026-12-09; the adapter calls `bedrock-runtime` and ignores an `endpoint` in the upstream). See "Mantle-only models".
- Pricing: keep the global list price (where a model has no global price, use the card's standard row); the endpoint does not change the catalog price. AWS says per-token prices are identical on runtime and mantle; Anthropic's docs say regional endpoints carry a 10% premium over global. The conflict is unresolved: mention it in the report and do not edit the price.

### Mantle-only models

Models whose card shows `bedrock-runtime` not supported and `bedrock-mantle` supported. Verified on a live deployment, 2026-12-09: `aws.google.gemma-4-31b` works this way; Gemma 4 26B-A4B and Grok 4.3 follow the same family and card notes (not run); `aws.google.gemma-4-e2b` was rebuilt from its card on 2026-12-29 and matched the committed file. Gemma's training cutoff is pretraining-only, so `updatedAt` stays unset (see `update-model-status`); Google's `ai.google.dev/gemma/docs/core/model_card_4` now redirects to `gemma.ai`, and the cutoff text lives on the Hugging Face card `huggingface.co/google/<model>-it` that the AWS card links. The E2B card's `reasoning_effort` recommendation is not copied into `defaults`; report it.

- Serve them through the OpenAI adapter, not the Bedrock adapter: `labels.adapter: openai`, `baseUrl: http://dial-model-provider/compat/openai`, `overrideName` = the Mantle model ID (plain, e.g. `google.gemma-4-31b`, `xai.grok-4.3`), only `openaiChatCompletions` in `interfaces`, no `compatible_model_id` label, and `upstreams: [{endpoint: https://bedrock-mantle.us-east-1.api.aws/<prefix>/chat/completions}]`. `labels.adapter` names the protocol the provider speaks to the upstream (OpenAI Chat Completions, which Mantle serves), not the model vendor; `aws.openai.gpt-*` already pair `aws` with `openai`.
- The path prefix differs per model: take the card's "In-Region endpoint URL" and append `/chat/completions` (`.../openai/v1` for Gemma 4 and Grok 4.3, `.../v1` for the other Mantle models). Use `us-east-1` unless the card does not list it there (Grok 4.3 and Gemma 4 31B list it).
- No `key` in the upstream: Gemma 4 31B works on a live deployment without one (presumably the provider authenticates with its own AWS credentials; unverified).
- Why not `/compat/bedrock`: that adapter calls Converse on `bedrock-runtime`, where the Mantle ID does not exist (`ValidationException ... The provided model identifier is invalid`), and it ignores an `endpoint` in its upstream.
- Not servable: a Mantle model that supports only the Messages API there (Claude Mythos 5): Chat Completions is not supported, so the OpenAI adapter cannot use it. Do not add such a model until the Bedrock adapter supports Mantle for it.
- Unchecked per model: `defaults`. `max_tokens` works for Gemma 4 31B; Grok 4.3 documents `max_completion_tokens` (default 131072) and has not been run.


| Variant | File suffix | `defaults` addition | `displayVersion` |
| --- | --- | --- | --- |
| Claude without thinking | `-without-thinking` | `custom_fields.configuration.thinking: {'type': disabled}` | `v1 (without Thinking)` |

Base `displayName`, `overrideName`, `limits`, `pricing`, `upstreams` and `status` stay identical.

## Adapter facts

Adapters are served by `epam/ai-dial-model-provider` as `/compat/<adapter>`. The adapter repository named below (`adapterRepo`) is where the *Supported models* README tables are read; the facts here were verified against it.

Verified: 2026-11-03 against https://github.com/epam/ai-dial-adapter-bedrock (`development`, README) and https://github.com/epam/ai-dial-adapter-anthropic (`development`). Re-check: the Supported models table, the `compatible_model_id` section, and the Claude client options (`mantle` / `legacy` / `converse`).

- The adapter serves only the deployment names in its *Supported models* table; any other name returns 404. Table: https://github.com/epam/ai-dial-adapter-bedrock#supported-models.
- `compatible_model_id` is per upstream (since adapter 0.37.0) and must be set on all upstreams of a deployment. For Claude through the Anthropic API it must hold the Bedrock name. `COMPATIBILITY_MAPPING` is deprecated.
- Claude `custom_fields.configuration` (from the Anthropic adapter): `thinking` (`{type: adaptive}`, `{type: enabled, budget_tokens: N}`, `{type: disabled}`), `effort` (`low`..`max`), `betas`, `enable_citations`.
- Caching: `features.cache_supported` (explicit breakpoints) or `auto_caching_supported` make Core route requests sharing a prefix to one upstream.
- Models that need `compatible_model_id` carry the `labels.compatible_model_id` label (`grep -l '^  compatible_model_id:' catalog/models/*`). As of 2026-12-07 none did: all former ones were native since adapter 0.46.0. Added 2026-12-23: `aws.anthropic.claude-opus-5-6` and `aws.anthropic.claude-sonnet-5-6` (mapped to `anthropic.claude-opus-5-5` / `anthropic.claude-sonnet-5-5`; neither adapter 0.47.0 nor `development` lists the 5.6 models).

## Quirks

- `gpt-oss-120b` / `-20b`: `overrideName` is `openai.gpt-oss-120b-1:0` / `openai.gpt-oss-20b-1:0` (runtime ID, same as the file name), not the Mantle ID. Do not migrate them to Mantle unless asked. Other existing files keep global IDs, which outrank Mantle; any further candidates are listed in the step report and migrated only in a batch the user approves.
- `pricing` stays at the global list price regardless of the endpoint; mention any Mantle premium in the report instead of changing the price.

- The same OpenAI model can exist as `azure.*` and `aws.openai.*`; Bedrock Global CRIS matches OpenAI/Azure global pricing, so a mismatch is worth flagging.
