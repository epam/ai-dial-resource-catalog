# Resource kinds

Everything under `catalog/` is a resource document. The resolver identifies documents by `(kind, name)`;
the folders below are a convention.

| Kind | Folder | Contents |
|---|---|---|
| `Model` | `catalog/models/` | Chat, embedding and other models per cloud platform. See [model-format.md](model-format.md). |
| `Application` | `catalog/application/` | DIAL applications (Quick Apps, RAG, scheduler, echo, ...). |
| `ToolSet` | `catalog/toolsets/` | MCP toolsets. |
| `ApplicationTypeSchema` | `catalog/applicationtypeschemas/` | Custom application type schemas (Quick App, External App, DIAL Loop). |

## Envelope

Every document has `apiVersion: catalog.dialx.ai/v1alpha1`, `kind`, `name`, `labels`, `metadata`, `spec`, and nothing else
at the top level. `name` equals the file name without `.yaml`; `metadata.path` equals `name`
(`metadata.bucket` defaults to `platform` and is omitted for models).

## Placeholders, not environments

The catalog is environment-neutral. Anything that differs per environment is a **label** that the spec references with
`@{labels.<key>}`, and the consumer overrides it:

```yaml
labels:
  backendUrl: http://dial-echo            # placeholder, set per environment
spec:
  endpoint: "@{labels.backendUrl}/openai/deployments/echo/chat/completions"
```

Rules for every kind:

- No credentials. Secrets (`client_secret`, API keys) are set by the consumer, never in the catalog.
- No role data or groups; those belong to the consumer ([architecture.md](architecture.md#ownership)).
- Hostnames are in-cluster placeholders (`http://dial-echo`) or `<angle-bracket>` markers, never real environment addresses.
- A new kind must also be added to `resources.<section>.include` in `ci/resolve.yaml` and `ci/apply.yaml`, otherwise the resolver neither validates nor renders it.

## Application and ToolSet

Both have public resolver schemas (`--print-schema application`, `--print-schema toolset`), which `scripts/validate.py` applies.
Quick Apps are `Application` documents whose `application_type_schema_id` references the `quickapps` type schema; their orchestrator
deployment and toolsets are labels too (for example `orchestratorDeploymentId`).

A toolset with OAuth lists every environment-specific value as a label (client ID, authorization and token endpoints, redirect URI);
the OAuth client must belong to the identity provider the chat signs users in with.

## ApplicationTypeSchema

The resolver publishes no schema for it, so only the envelope is checked. `$id` and `dial:applicationType*Endpoint` values
are DIAL schema identifiers and in-cluster service URLs.
