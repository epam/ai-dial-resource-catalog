---
name: update-model-limits
description: Audit and update `spec.limits` (maxPromptTokens, maxCompletionTokens, maxTotalTokens) of models in catalog/models/*.yaml against the context window and max output tokens in the cloud providers' official model pages. Use when asked to actualize, refresh, or check model limits, context windows, or max tokens.
---

# Update model limits

Sets `spec.limits` to the provider's official figures. Follow `_shared/audit-loop.md`; the pages to read are in the *Sources* (Limits) section of `_providers/<prefix>.md`.

## Contract

- **Input**: optional provider scope (`--prefix`); default is every provider, one PR each.
- **Output**: edits only to the audited fields, regenerated `examples/`, a report (file, old, new, source). PR per `_shared/open-pr.md`: type `fix`, title `fix: update limits of <n> <Provider> model(s)`, branch `limits-<provider>-<YYYY-MM-DD>`.
- **Unattended**: no question is asked; anything not verified stays unchanged and is listed. A cloud page that contradicts the vendor page is reported, never averaged.

## Rules

- Values are the **official figures**: not a catalog cap, not a pricing-tier threshold (such as the 272K price tier for GPT). If the cloud page and the vendor page disagree, use the cloud page and report the difference.
- Keep each file's key shape: `maxPromptTokens` + `maxCompletionTokens` when the page gives separate input and output limits; `maxTotalTokens` (optionally with `maxCompletionTokens`) when it gives one context window. Embeddings: `maxPromptTokens` only. If the page's shape disagrees with the file's, report it and do not convert the keys unless asked.
- Write `128K` as `128000`, `1M` as `1000000`; use the exact figure when the page gives one (`1048576`, `65536`).
- Variants sharing one `overrideName` get identical limits. `dial.*` twins copy the matching `azure.*` file.
- Skip `status: eol` models, and media models (image, video, audio) whose page gives no token limits.
- Only the numbers inside `limits:` change; paths are `spec.limits.maxPromptTokens` / `maxCompletionTokens` / `maxTotalTokens` (integers). A key the file lacks is a key-shape change: the script exits 2, do it by hand.

## Procedure

1. Run the audit loop for `limits`: `python scripts/audit.py list --field limits --skip-eol`.
2. Read the provider file's Limits source; extract the context window and max output tokens per model, matched on `overrideName`.
3. Compare. Change a value only when the page supports it; otherwise list the model as *unverified*. Never use the sibling's value as a substitute.
4. Write the patch and `python scripts/audit.py apply patch.json --write` (audit loop steps 6-7).
5. Report a table: file, old, new, source. Then the unverified models, key-shape mismatches, and cloud-versus-vendor disagreements. Open the PR per `_shared/open-pr.md` (interactive: when asked).

## Gotchas

- A page can show total context only. Then `maxTotalTokens` is the only supported key; do not invent a prompt/completion split.
- Some pages give a larger context for a beta tier; use the generally available figure and mention the beta one.
- Several upstream IDs can share one model page; match the exact version row (`gpt-6.1-sol (2026-09-29)`), not just the family.
