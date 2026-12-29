---
name: update-model-naming
description: Audit and update `spec.displayName` and `spec.displayVersion` of models in catalog/models/*.yaml against the names and versions shown in the cloud providers' official catalogs (AWS Bedrock, Azure Foundry, GCP Model Garden). Use when asked to actualize, refresh, fix, or check model names, display names, or display versions.
---

# Update model naming

Sets `spec.displayName` and `spec.displayVersion` so they match how the provider's official catalog presents the model. Follow `_shared/audit-loop.md`; the catalog URLs and the per-provider `displayVersion` rules are in the *Sources* (Naming) and *Identity* sections of `_providers/<prefix>.md`.

## Contract

- **Input**: optional provider scope (`--prefix`); default is every provider, one PR each.
- **Output**: edits only to the audited fields, regenerated `examples/`, a report (file, old, new, source). PR per `_shared/open-pr.md`: type `fix`, title `fix: update names of <n> <Provider> model(s)`, branch `naming-<provider>-<YYYY-MM-DD>`.
- **Unattended**: no question is asked; anything not verified stays unchanged and is listed. GCP non-Anthropic, non-Gemini models (embeddings, `multimodalembedding`, Veo) are listed, not changed, in unattended mode.

## Rules

- `displayName` is the model name as the provider's catalog shows it. Never put the version, the variant or an `@date` suffix in it (`Claude Haiku 4.5`, not `Claude Haiku 4.5 20251001`).
- `displayVersion` is the version, per provider file: AWS and Azure use the catalog's version exactly; GCP uses none for Anthropic models, and `Stable` / `Preview` forms for Gemini variants.
- A difference in letter case, hyphen or space alone is never a reason to change `displayName` (`gpt-5-mini` vs `GPT-5 mini`). Change it only when the wording or the number differs. Families outside GPT keep the repo's existing style (`o3 mini`, `Sora 2`, `text-embedding-3-large`).
- Variants sharing one `overrideName` keep an identical `displayName`; `displayVersion` distinguishes them, keeping the existing parenthesised suffix (`v1 (without Thinking)`, `2026-07-09 (reasoning)`, `Stable (with thinking)`).
- If the page shows no version for an AWS or Azure model, leave the current value and report it. Do not invent one.
- Only the `displayName:` and `displayVersion:` lines change. To drop a version, patch it to `null`.

## Procedure

1. Run the audit loop for `displayName` / `displayVersion`: `python scripts/audit.py list --field naming`. Patch paths: `spec.displayName` (reaches the whole variant group) and `spec.displayVersion` (target is a **file name**; the script also updates its DIAL twin; `null` removes the line). The script quotes versions YAML would read as numbers or dates.
2. Apply the variant rules of the provider file (GCP Gemini: one file means no version; several files mean `Stable` plus `Stable (details)`, or `Preview` when the page says Preview).
3. Report GCP non-Anthropic, non-Gemini models (embeddings, `multimodalembedding`, Veo) explicitly, so the user can confirm.

## Gotchas

- Quote versions YAML would read as numbers or dates: `"1.0"`, `"001"`, `"2025-04-14"`. An unquoted `001` becomes an int and breaks the schema. Versions with letters or parentheses need no quotes.
- AWS `overrideName` carries a geo prefix and a `-v1:0` suffix; strip them when matching against the catalog, but they belong in neither field.
- GCP IDs with `@default` or `@20251001` are upstream details. Anthropic on GCP gets no version even if the ID has a date.
