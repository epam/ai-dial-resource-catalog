---
prefix: dial
platform: dial
provider: azure-openai
adapter: dial
baseUrl: http://dial-model-provider/compat/dial
upstreams: none
adapterRepo: epam/ai-dial-adapter-dial
issueRepo: epam/ai-dial-model-provider
---

# DIAL gateway twins (`dial.*`)

Read by `add-model` and the `update-model-*` skills. The frontmatter above is machine-read by `scripts/validate.py`.

`adapterRepo` is for reference only: the `compatible_model_id` label and issue flow (`add-model/references/compat-issue.md`) does not apply to `dial.*`.

## Identity

`dial.<id>` is the gateway twin of `azure.<id>`: a literal copy that differs only in:
- `name` and `metadata.path` (equal to `name`);
- `labels.adapter: dial` and `spec.provider: dial` (the platform is the gateway, not Azure).

Create a twin only when asked. A later change to the azure file must be repeated in the twin by hand. `author`, limits, pricing and status are the same as the azure file.

## Sources

Same as `azure.md`: for naming, pricing and lifecycle, check the underlying model on the Azure pages. A twin with no azure counterpart is `unverified`.

## Upstreams

None. `upstreams: []`.

## Interfaces

Only `openaiChatCompletions` (`{mode: passthrough}`), for every `dial.*` model. Do not copy `openaiResponses`, `anthropicMessages` or a plugin interface (`openaiDecisions`, from `azure.gpt-6-luna`) from the matching `azure.*` file: the DIAL gateway twin supports Chat Completions only (`dial.gpt-5.5-*` omit it). This is the one place where a `dial.*` file differs from its azure twin beyond `name`, `metadata.path` and `labels.adapter`. Revisit only with official evidence that the gateway serves Responses.

## Variants

Twins exist for the Azure variants (`-reasoning`, `-with-web-search`) too; copy the matching azure variant file.

## Adapter facts

Adapters are served by `epam/ai-dial-model-provider` as `/compat/<adapter>`. The adapter repository named below (`adapterRepo`) is where the *Supported models* README tables are read; the facts here were verified against it.

The `dial` adapter label marks the DIAL gateway. unverified: the adapter's repository and its configuration are not documented in the sources reviewed for this catalog.

## Quirks

- Edit the azure file first, then mirror every shared field.
