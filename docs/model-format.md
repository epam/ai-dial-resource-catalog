# Model file format

A model is one YAML file, `catalog/models/<name>.yaml`, of kind `Model`. The structure is defined by the
public JSON Schema of [ai-dial-catalog-resolver](https://github.com/epam/ai-dial-catalog-resolver)
(`ai-dial-catalog-resolver --print-schema model`); this page documents the catalog's own
conventions on top of it. They are enforced by `scripts/validate.py` (see [validation.md](validation.md)).

## Example

```yaml
---
apiVersion: catalog.dialx.ai/v1alpha1
kind: Model
name: aws.anthropic.claude-opus-4-8   # equals the file name; <cloud>.<model-id>
labels:
  adapter: bedrock
  capability: coding
  modality: text-image
  status: ga                          # ga | eos | eol
spec:
  type: chat
  displayName: Claude Opus 4.8
  author: Anthropic
  provider: aws                       # aws | gcp | azure | dial
  # deprecationDate: "2026-01-15"     # optional: provider designates the model deprecated
  # endOfService: "2026-07-15"        # optional: provider ends access
  # updatedAt: 1767225600000        # optional: provider's training-data cutoff (epoch ms)
  features:
    tools_supported: true
    cache_supported: true
  pricing: {unit: token, prompt: "0.000005", completion: "0.000025"}
  overrideName: global.anthropic.claude-opus-4-8   # provider-side model id
  baseUrl: http://dial-model-provider/compat/bedrock # placeholder, set per environment
  interfaces: {openaiChatCompletions: {mode: passthrough}}
  upstreams: []
  userRoles: []
  # ... (full spec)
```

- `apiVersion` is `catalog.dialx.ai/v1alpha1`.
- Only `apiVersion`, `kind`, `name`, `labels`, `metadata`, `spec` are allowed at the top level (all kinds).
  `metadata.path` places the resource in DIAL Core and equals `name`; `bucket` defaults to
  `platform` and is omitted.
- Top-level `spec` fields are lowerCamelCase. Keys inside `features`, `defaults`, `defaultHeaders`
  and `upstreams[].extraData` are passed through verbatim (e.g. `tools_supported`, `max_tokens`,
  `compatible_model_id`); the schema does not constrain them.
- `baseUrl` is a placeholder for the model-provider service (`ai-dial-model-provider`): `http://dial-model-provider/compat/<adapter>` with `<adapter>` = `bedrock`, `openai`, `vertexai` or `dial`. Consumers replace it per environment.
- `name` is the identity key in every merge layer and must match the file name
  (`gcp.claude-opus-5@default.yaml`; `:` and `@` are allowed).

## Conventions

- `name` must equal the file name without `.yaml`; `(kind, name)` is unique. `metadata.path` equals `name`.
- Top-level key order: `apiVersion`, `kind`, `name`, `labels`, `metadata`, `spec`.
- `spec` order: `type`, `displayName`, `displayVersion`, `author`, `provider`, `deprecationDate`, `endOfService`, `updatedAt`, `iconUrl`, `description`,
  `descriptionKeywords`, `inputAttachmentTypes`, `features`, `defaults`, `limits`, `pricing`, blank line,
  `baseUrl`, `overrideName`, `interfaces`, `upstreams`, `userRoles`,
  `defaultHeaders`, `interceptors`.
- Naming and platform/adapter pairing (`spec.provider` is the platform, `labels.adapter` the adapter):
  - `aws.<vendor>.<model>`: Bedrock ID without the `us.`/`global.` prefix; `overrideName` is the full Bedrock ID (prefer `global.`, then the bare region ID, then the geo ID); `aws` / `bedrock`.
  - `azure.<model>` (no version date in `name`, file name or `overrideName`): `azure` / `openai`.
  - `gcp.<overrideName>` (e.g. `gcp.claude-opus-5@default`): `gcp` / `vertex`; variant suffixes `-google-search`, `-with-thinking`, `-thinking`.
  - `dial.<azure id>`: gateway twin of an azure file, kept in sync **by hand**. Only `name`, `metadata.path`, `spec.provider` (`dial`), `labels.adapter` (`dial`) and `interfaces` differ: `dial.*` has only `openaiChatCompletions`.
- Labels: `adapter`, `capability`, `modality`, `status` (`ga` | `eos` | `eol`); optional `data_retention: required` (next bullet); optional last `compatible_model_id` (quoted) only while the adapter does not list the model natively. It mirrors `extraData.compatible_model_id` of every upstream (checked by `validate.py`), with `# tracked: <issue URL>`; `update-model-compat` removes it. `aws.*` / `gcp.*` only; `dial.*` never.
- `labels.data_retention: required` only where the provider's model card says the account or project must opt in to data retention, review or sharing before the model can be used; keep the mode in a trailing comment. No label means no documented requirement. It is metadata for consumers (for example a group selecting `.labels.data_retention == "required"`); the catalog cannot enforce it.
- Spec dates, only from official pages (`deprecationDate` and `endOfService` quoted `"YYYY-MM-DD"`): `provider` (required; `aws` | `gcp` | `azure` | `dial`), optional `deprecationDate` (provider designates the model deprecated; deployments still work), optional `endOfService` (provider ends access; unavailable through DIAL too), optional `updatedAt` (provider's published training-data cutoff, an integer: epoch ms at UTC midnight, e.g. `1780272000000` for 2026-06-01; a month-only cutoff uses the 1st of that month).
- `features` use snake_case keys (`tools_supported`, `cache_supported`, ...). `defaults` is passed through verbatim.
- `limits`: `maxPromptTokens` + `maxCompletionTokens`, or `maxTotalTokens`.
- `pricing`: `unit: token` with USD-per-token values as strings (`prompt`, `completion`, optional `cacheRead`, `cacheWrite`). A model with a published long-context rate (Haiku 5.5, Gemini Pro, GPT-5.4+) has each price as a conditional `{test: {field: promptTokens, operator: ">", value: <n>}, ifTrue: "<long>", ifFalse: "<short>"}`; models without one stay flat strings. Details: [pricing rules](../.agents/skills/update-model-pricing/SKILL.md).
- `upstreams`: `[]` for azure/dial/most aws. GCP uses `[{extraData: {region}}]`, and a `gcp.claude-*` model (it has `anthropicMessages`) also gets `id: <name>` as the first key of its upstream: Core answers `503 Upstream is missing required id` on `/anthropic/v1/messages` without it; aws adds `extraData.region` only for a model with no In-Region support in the adapter's default region (see `_providers/aws.md`). `extraData.compatible_model_id` only for a model the adapter does not list (with the label above). Wrong values fail at runtime (404), not in validation.
- `baseUrl` is a placeholder for the model-provider (`ai-dial-model-provider`): `http://dial-model-provider/compat/<adapter>` with `<adapter>` = `bedrock`, `openai`, `vertexai` or `dial` (the provider files say which) and the comment `# placeholder, set per environment`. `endpoint` and `responsesEndpoint` are not used, except `upstreams[].endpoint` on `aws.*` models served by `/compat/openai`: `aws.openai.gpt-*` and the Mantle-only models (see `_providers/aws.md`).
- `interfaces`: `openaiChatCompletions: {mode: passthrough}` always (`openaiEmbeddings` for embeddings); `openaiResponses` / `anthropicMessages` (same value) only when the model supports that API. The decision-model APIs are the exception, see [Plugin interfaces](#plugin-interfaces). Never `openaiResponses` on `aws.*` (the Bedrock adapter has no Responses support, including `aws.openai.*`), and `dial.*` has `openaiChatCompletions` only.
- Consumer placeholders stay empty: `userRoles: []`, `defaultHeaders: {}`, `interceptors: []`.
- Quote values YAML would read as numbers/dates.
- Files sharing one `overrideName` (variants) must keep identical limits, pricing, status and `displayName`.
- Resolver merge semantics: maps merge recursively, arrays are replaced, `null` deletes a key.

## Plugin interfaces

The Decisions APIs are served by [ai-dial-model-provider-plugin](https://github.com/epam/ai-dial-model-provider-plugin), a DIAL Core plugin, not by an `ai-dial-model-provider` adapter behind `baseUrl`. Three interface names select it:

| Interface | API | `labels.adapter` / plugin entry | Models |
| --- | --- | --- | --- |
| `openaiDecisions` | OpenAI Decisions (`/v1/decisions`) | `openai` / `model-provider-openai` | `azure.gpt-6-luna` |
| `typesafeSystemOne` | TypeSafe System One (`/v1/systemone`) | `openai` / `model-provider-openai` | `azure.decision-1.1` |
| `geminiDecisions` | Gemini Decisions (`/v1beta/decisions`) | `vertex` / `model-provider-vertexai` | `gcp.gemini-decision-2` |

- An entry is `{baseUrl: dial-plugin://model-provider-<adapter>}` with no `mode` (`baseUrl`, not `base_url`: DIAL Core reads both, the catalog writes camelCase like every other key, and the resolver renders `base_url` in Terraform): the URL names a plugin entry of the consumer's DIAL Core `plugins` section (`<adapter>` is the last segment of the provider file's `baseUrl`). `openaiDecisions` may add `features: {autoCachingSupported: true}` (prompt caching of the Decisions API; only booleans, only that key).
- An interface `baseUrl` overrides the model's `baseUrl` for that interface, so a model can keep chat completions and Responses on `baseUrl` and add a plugin interface to the same file. `azure.gpt-6-luna` does: the Decisions API bills the model's own input price and reports no completion tokens, so limits, pricing and status stay shared (not a variant file).
- A model whose interfaces are all plugin interfaces (the decision models `azure.decision-1.1`, `gcp.gemini-decision-2`) has no `openaiChatCompletions` and **no `baseUrl`**. Such a model is `type: chat`, has `maxPromptTokens` only in `limits` (it generates no output) and `completion: "0"` in `pricing`.
- The interface is allowed only for the adapter in the table; `dial.*` twins never get one.
- Consumer-owned: the plugin entry itself (`plugins.model-provider-<adapter>` in Core) and, for `azure.*`, the upstream: the plugin needs `id` on every upstream, and an upstream with a URL lists the interface it serves, `upstreams: [{id: ..., baseUrl: ..., key: ..., interfaces: {<interface>: {}}}]` (arrays replace on merge, so the consumer's upstream carries all of it). `gcp.*` sets `id` and `extraData.region` like its Claude models; the project comes from the plugin entry's `GCP_PROJECT_ID` or a consumer `extraData.project`.
- `validate.py` checks the URL, the keys, the adapter and the absence of `baseUrl` (see [validation.md](validation.md)).
