---
name: update-model-pricing
description: Audit and update `spec.pricing` (prompt, completion, cacheRead, cacheWrite) of models in catalog/models/*.yaml against the cloud providers' official price lists. Use when asked to actualize, refresh, or check model prices / pricing / costs.
---

# Update model pricing

Syncs `spec.pricing` with the providers' current list prices. Follow `_shared/audit-loop.md`; the machine-readable price sources and their filters are in the *Sources* (Pricing) section of `_providers/<prefix>.md`.

## Contract

- **Input**: optional provider scope (`--prefix`); default is every provider, one PR each.
- **Output**: edits only to the audited fields, regenerated `examples/`, a report (file, old, new, source). PR per `_shared/open-pr.md`: type `fix`, title `fix: update pricing of <n> <Provider> model(s)`, branch `pricing-<provider>-<YYYY-MM-DD>`.
- **Unattended**: no question is asked; anything not verified stays unchanged and is listed. A `DIFF` from `price.py` is a lead: confirm it on the model card, and when card and list disagree keep the catalog value and list it.

## Script first (AWS)

`python .agents/skills/update-model-pricing/scripts/price.py aws [--out patch.json]` compares every `aws.*` price with the two public AWS price lists, in USD per 1M. It matches by model ID first (the `overrideName`), then by vendor + `displayName`, and compares against the row the file's route needs: **global** (`global.` ID), **geo** (`us.`/`eu.`/`apac.`; a regional row is accepted, since CRIS bills the in-Region price), **regional** (bare ID; a Mantle row is accepted when there is no other) or **mantle** (a `bedrock-mantle` upstream). Output lines: `DIFF` (flat or tier prices that differ; `--out` writes a patch for `audit.py apply`, tier tests are copied from the file), `SCOPE` (the list has no row for the file's endpoint, only others: not compared), `TIER` (a tier appears in the list but the file is flat, or a nested conditional: you decide) and `UNMATCHED` (no ID or name match: read the card). Ultrafast, priority, flex, batch, 1h-TTL, reserved and provisioned rows are skipped.

Treat a `DIFF` as a lead, not a verdict: check it against the model card's Pricing section first. Found 2026-12-15: Haiku 4.5 on Bedrock was priced with the regional +10% rows although its ID is `global.` (fixed); `aws.openai.gpt-5.6-sol` differs, but the card says Global CRIS 4 / 8 and 20 / 30 (cache read 0.4 / 0.8, 30-minute write 5 / 10), which is what the catalog has, so the list rows are the odd ones and nothing was changed. `price.py aws --model <overrideName>` prints the standard rows of one upstream ID, for a model that is not in the catalog yet (`add-model`). Azure and GCP have no reliable machine mapping yet: use the sources in the provider files. `price.py token|per1m` converts units.

## Conventions

- Values are USD **per token** as strings (`"0.000002"` is $2 per 1M). `unit: token` unless the file uses `char_without_whitespace` (per character; embeddings).
- Fields: `prompt`, `completion`, `cacheRead`, `cacheWrite`. Use the 5-minute cache write price.
- Use the **standard tier, global endpoint**. Ignore batch, flex, priority, provisioned, fast mode and data-zone/regional premiums. For a regional upstream, the global price is still the convention unless existing files clearly use the regional one.
- **Context-length tiers** become a conditional price (next section). A model has a tier only when the official source lists a different long-context rate; the threshold comes from the same source. Known thresholds: Claude Haiku 5.5 `> 100000`, Gemini Pro `> 200000`, OpenAI GPT-5.4 and later (Azure and `dial.*` twins) `> 272000`. All other Claude 4.6+ models bill the full 1M context at the standard rate, and most Gemini Flash / GPT mini/nano/codex rows have equal or no long rates: those stay flat. Never invent a tier; a model whose source shows no long-context rate keeps flat string prices.
- Variants sharing one `overrideName` get the same price. Skip `status: eol` models.

## Conditional (tiered) pricing

When the source has a long-context rate, write each price the model has as a conditional price. The resolver (0.3+) passes it through to Core JSON and writes it to Terraform as `test` / `if_true` / `if_false`; `test.value` is a YAML number for token thresholds (the Terraform provider takes it as a string and sends a number to Core); a quoted string is also accepted, e.g. `"1h"` for the cache-write TTL tier, the branches are quoted strings.

```yaml
  pricing:
    unit: token
    prompt:
      test:
        field: promptTokens
        operator: ">"            # quote it: a bare > is YAML block syntax
        value: 100000
      ifTrue: "0.0000005"        # long context (prompt over the threshold)
      ifFalse: "0.0000001"       # short context
    completion: {test: ..., ifTrue: ..., ifFalse: ...}   # same shape, same test
```

Rules:

- `field` is always `promptTokens`. The operator is `>` and the value is the highest short-context size (`100000`, `200000`, `272000`), so `ifFalse` is the short (<= threshold) price the flat convention used before, and `ifTrue` the long rate.
- Convert **every** price field the file already has (`prompt`, `completion`, and `cacheRead` / `cacheWrite` when present), each with its own long rate, and use the same `test` for all of them. Do not add cache fields that are absent; mention them in the report. A model's long-rate source may omit a cache row: then report it instead of guessing.
- Fields the source gives one rate for (equal short and long) stay flat strings. Mixing flat and conditional fields in one file is fine.
- `unit` stays `token`; embedding models and per-unit prices are never conditional.
- Variants sharing one `overrideName` get identical pricing, conditional or not.
- A model with no long-context rate in the sources stays exactly as it is (flat strings). Do not wrap it in a condition with equal branches.
- The validator (`scripts/validate.py`) accepts a string or a conditional object whose `test` is `{field, operator, value}` and whose branches are strings or nested conditionals.
- Check the result with the resolver: `OUT_DIR=../.out/tf ai-dial-catalog-resolver -c resolve.yaml --format tf` (from `ci/`) and look at the `pricing = {...}` block of one converted file.

## Procedure

1. Run the audit loop for `pricing`: `python scripts/audit.py list --field pricing --skip-eol` (USD per 1M tokens; a conditional price prints as `[promptTokens>272000: long | short]`). Note promotions with end dates.
2. Fetch each provider's sources from its provider file. The HTML pricing pages are JS-rendered; prefer the machine-readable sources listed there.
3. Cross-check Claude models against the Anthropic list price (`https://platform.claude.com/docs/en/about-claude/pricing`). Bedrock global and Vertex global match it.
4. Patch only values that differ, inside `pricing:`: `{"target": ..., "path": "spec.pricing.prompt", "value": 2.5}` takes USD **per 1M** and writes the per-token string. A conditional price is `"value": {"test": {"field": "promptTokens", "operator": ">", "value": 272000}, "ifTrue": <long per 1M>, "ifFalse": <short per 1M>}`. Add a missing `completion` for chat models; do not add cache fields that are absent unless asked (mention them in the report). A nested conditional (the `ttl` cache-write tier inside a `promptTokens` tier) and a non-`token` unit exit 2: edit those by hand.
5. For each model, also read the **long-context** rate from the same source (provider file, *Pricing*). Found a different rate: use or update the conditional price. None: leave the prices flat. Report which models are tiered.

## Gotchas

- Cache price typos happen (`0.000000002` vs `0.00000002`). Sanity-check: cache read is 0.1x prompt (0.05x for Opus 5.5 / Sonnet 5.5 / GPT-6.1 Sol, 0.025x for Fable 5.1). GPT-6.1 Sol cache write is 1.25x prompt (30-minute TTL). In a conditional price check each branch: Haiku 5.5 long rates are 5x the short ones for all four fields.
- A Claude price copied from another tier (e.g. Haiku 5.5 at an Opus price) is a typo class too: compare with the Anthropic rate card.
- Anthropic counts all input tokens of a request, cache reads and writes included, toward the Haiku 5.5 threshold, which matches `promptTokens`.
- Claude cache read prices changed for Opus 5.5 / Sonnet 5.5 (0.05x); other Claude models are 0.1x.
- A `unit` that disagrees with the number's scale (e.g. `char_without_whitespace` with a per-token value) is a suspected unit error: report it, do not change it.
- Per-unit prices (Search/Maps grounding, Veo per second) are not per-token; never fold them into `prompt`/`completion`.
- The same OpenAI model can be `azure.*` and `aws.openai.*`; a price mismatch between them is worth flagging (see `_providers/aws.md`).
- Provider-specific promotions and quirks (e.g. Gemini 3.x Flash discount) are in the provider files.
