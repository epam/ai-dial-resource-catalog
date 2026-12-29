---
name: update-model-compat
description: Audit models labelled `compatible_model_id` in catalog/models/*.yaml against the adapters' Supported models tables, and remove the label and `extraData.compatible_model_id` once the adapter lists the model natively. Use when asked to clean up, actualize, refresh or check compatible_model_id, compat mappings, or models "not yet supported by the adapter".
---

# Update model compat

A model the adapter does not list natively carries two things: `spec.upstreams[].extraData.compatible_model_id` (what the adapter reads) and the mirror `labels.compatible_model_id: "<same value>"` (the filterable marker), usually with a `# tracked: <issue URL>` comment. When the adapter starts listing the model, both go. Follow `_shared/audit-loop.md`; the adapter repo of each provider is `adapterRepo` in the frontmatter of `_providers/<prefix>.md`. `dial.*` is out of scope (no label, no issue).

## Contract

- **Input**: none. It reads every file with `labels.compatible_model_id` and the adapter READMEs at their latest release tags.
- **Modes**: *report* (`compat.py audit`, dry run, no PR): the compatibility check, prints one summary line (`native`, `still compat`, `broken`, `next release` counts), then each group and the tracking issues; this is what a scheduled check runs. `--prefix aws|gcp` limits it to one provider. *apply* (`--write`): removes labels of native models, then PR per `_shared/open-pr.md`: type `chore`, title `chore: drop compatible_model_id for <n> model(s)` (`1 model`, `N models`) (`<n>` = changed model files, as `compat.py` prints), branch `compat-<YYYY-MM-DD>`.
- **Unattended**: the "ask before writing" step is replaced by the script's own rules (released tag only, exact table cell). Models listed only on the adapter's `development`, broken mappings and moved issues go to the report, never to an edit. Issues are never closed or commented on.

## Script first

`python .agents/skills/update-model-compat/scripts/compat.py audit` does the whole audit: it reads every `compatible_model_id` file, fetches each `adapterRepo` README at its **latest release tag**, parses only the *Supported models* tables, and prints native / still-compat / broken-mapping groups plus the tracking-issue URLs. Dry run by default; show the plan to the user, then `--write` removes the label, comment and `extraData` mapping per group, runs `validate.py` and restores the files if it fails. Exit 2 (README unreachable or its shape changed): follow the manual procedure below. The script only handles `aws.*` / `gcp.*` shapes; anything it leaves is reported.

## Rules

- **Native** = the file's `overrideName`, minus any `global.` / `us.` / `eu.` / `apac.` prefix, is a deployment name in the *Supported models* tables (chat and embedding) of the adapter README at its latest release tag (`https://raw.githubusercontent.com/<adapterRepo>/<tag>/README.md`). Match on the exact cell. `[...]` in a cell marks an optional part (`gemini-3.1-flash-lite[-preview]`, `claude-opus-4-6[@default]`), so both spellings match. A name that appears only in prose, in the compatibility-mode section or in examples is not native.
- Only a **released** adapter counts: read the README at the latest release tag (`gh release list -R <adapterRepo>`), not `development`. A model that only `development` lists is "next release": keep the label and report it. Found 2026-12-15: 21 models (Qwen3, Mistral, Kimi, Grok 4.6 / 4.7, Writer, Nova 2 Lite, Fable 5.1 / 5.2 on Bedrock) were listed on `development` (merged 2026-12-10) but not in adapter 0.47.0 / model-provider 0.2.0 (both 2026-12-09), so their mappings were restored.
- A closed tracking issue (`gh issue view <url> --json state,stateReason`) is a hint only. Never treat the issue state as proof, and never close or comment on issues yourself.
- Not native: leave the label and `extraData` alone. Check that the value still appears in the table (a mapping to a removed deployment is broken: report it).
- Edit per `overrideName` group, never per file: variants (`-with-thinking`, `-google-search`, DIAL twins' azure files) must change together.
- Skip nothing by status: an `eos` model that is native loses its label too. For a not-native `eol` / `eos` model, do not propose an issue; list it in the report.

## Removal edit

1. Delete `labels.compatible_model_id` and its `# tracked:` comment.
2. Delete `compatible_model_id` from every upstream's `extraData`.
3. If an `extraData` is then empty, delete that upstream. If `upstreams` is then empty, write `upstreams: []`. GCP keeps `region` in `extraData`; so a GCP upstream stays, with only `region`.
4. Edit nothing else.

## Procedure (manual fallback: only when `compat.py` exits 2)

1. Run the audit loop: `python scripts/audit.py list --field compat` lists every file with `labels.compatible_model_id` (name, `overrideName`, status, value, `# tracked:` link) and the `adapterRepo` per prefix.
2. Group by prefix, read `adapterRepo`, fetch the README of each repo into the scratchpad, and parse only the *Supported models* tables.
3. Classify each `overrideName` group: native / not native / unverified (README or table unreadable).
4. Show the planned removals as a diff summary and **ask before writing** (unattended: the plan is the report; write only the `native` group).
5. Apply, then `python scripts/validate.py`.
6. Report: removed models (with the table row as the source), still-compat models, unverified models, and the tracking-issue URLs of the removed ones for the user to close or comment on. Open the PR per `_shared/open-pr.md` (interactive: when asked); report mode opens none.

## Gotchas

- **Open ruling:** the AWS adapter table has `mantle` and `legacy` support columns (a row can be mantle-only or partly legacy, 🟡). The script and the skill count any row in the *Supported models* table as native; whether a mantle-only row is native for a file whose upstream uses the legacy Bedrock runtime is not decided. Report such a row under *needs a decision* when you see it.

- The README tables change between adapter releases; record the fetch date and the release tag in the report.
- A native model may need a different `overrideName` form than the file has (for example a mantle name versus a CRIS ID). If only a different form is listed, report it as unverified instead of removing the mapping.
- A tracking link may point to an adapter repo whose issue has moved to `epam/ai-dial-model-provider`. Do not guess a new URL: report any link whose issue moved or no longer resolves, so the user can update it.
- `docs/model-format.md` and the provider files list the models that "need" a mapping; those lists go stale, so the table, not the docs, decides.
