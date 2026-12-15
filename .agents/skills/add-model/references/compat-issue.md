# Models the adapter does not list: label and issue

Read when the model's `overrideName` (minus any `global.` / geo prefix) is **not** in the *Supported models* tables of the adapter README on `development` (`https://raw.githubusercontent.com/<adapterRepo>/development/README.md`; `adapterRepo` is in the frontmatter of `_providers/<prefix>.md`). Applies to `aws.*` and `gcp.*`. `dial.*` never takes this flow. `azure.*` is out of scope too: the OpenAI adapter has no compat mapping (its README only has `overrideName` and `*_DEPLOYMENTS`), so Azure files keep `upstreams: []` and take no label.

**Where issues go.** Adapters are served by the model-provider (`epam/ai-dial-model-provider`). File the issue in `issueRepo` (frontmatter of `_providers/<prefix>.md`), never in `adapterRepo`, which is only where the *Supported models* tables are read. A `# tracked:` link may point to an adapter repo; keep it until its issue has moved, then update it to the new URL.

## 1. The file

Set the mapping as the provider file's Upstreams section says, then add the mirror label as the **last** key of `labels`, quoted, with the tracking issue after the `#`:

```yaml
labels:
  adapter: bedrock
  capability: coding
  modality: text-image
  status: ga
  compatible_model_id: "anthropic.claude-opus-4-6-v1"  # tracked: https://github.com/epam/ai-dial-model-provider/issues/123
```

The label equals `extraData.compatible_model_id` of every upstream (`validate.py` checks this). Variants sharing an `overrideName` get the same label and link. Remove both when the adapter lists the model: `update-model-compat`.

## 2. The issue

One issue per adapter (`bedrock`, `vertex`) per run, one row per model (or per `overrideName`, when variants share one).

1. Search for an open one, more than once: by each `overrideName` (without prefix), by a vendor/family word, and by generic titles (`gh issue list --repo <issueRepo> --state open --search "support new models"`, "add models", "support"), then read any hit. A plain `Add native support` search misses issues like "feat: support new models". If one covers the model, do not create a new issue: offer to **comment** on it with the table (editing someone else's issue needs an explicit yes), and use its URL for `# tracked:`. Search `<adapterRepo>` as well: an existing issue may still be filed there.
2. Write the draft to the scratchpad (never into the repo):
   - Title: `[<adapter>] Add native support for <model name(s)>`, where `<adapter>` is the `labels.adapter` value (`bedrock`, `vertex`): the model-provider repo serves every adapter, so the title names it
   - Body: one sentence (these models currently work through `compatible_model_id`), then the table:

     ```markdown
     | Cloud | Upstream model id | Compatible model id |
     |---|---|---|
     | AWS | global.anthropic.claude-opus-5-5 | anthropic.claude-opus-4-6-v1 |
     ```

     `Cloud` is `AWS` or `GCP`; `Upstream model id` is `spec.overrideName`; `Compatible model id` is the mapping value.
3. **Preview.** Show the target repo, the title and the body exactly as they will be posted, and stop. Create nothing until the user explicitly approves in chat. An edit request means preview again.
4. After approval: `gh issue create --repo <issueRepo> --title "<title>" --body-file <draft>`. Put the printed URL after `# tracked:`.
5. If `gh` or `GH_TOKEN` is missing (`gh auth status`), print a prefilled link instead and let the user submit it: `https://github.com/<issueRepo>/issues/new?title=<urlencoded>&body=<urlencoded>`. Leave `# tracked:` out until the user gives the URL.

Do not create issues for `eol` or `eos` models; list them in the report. Never print or embed tokens in remote URLs; GitHub calls use `GH_TOKEN` only.
