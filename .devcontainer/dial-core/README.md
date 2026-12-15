# Local DIAL Core

A disposable [DIAL Core](https://github.com/epam/ai-dial-core) (plus Valkey) for testing the catalog against a real API. Development only; it holds only a demo key. It is defined in `../docker-compose.yml` and starts with the devcontainer; there is nothing to run on the host.

| | |
|---|---|
| URL inside the devcontainer | `$CORE_URL` (`http://core:8080`) |
| Admin key | `$CORE_API_KEY` (the demo key from `core/config.json`) |
| Data and logs | `/var/dial-core/data`, `/var/dial-core/logs` (read-only) |
| Host access | none; develop inside the devcontainer |

Core starts empty every run: it wipes its data and logs when it starts, so re-apply the catalog after the devcontainer starts. They live in the named volumes `core-data` and `core-logs`, not in the repo or on the host, and the workspace mounts them read-only at `/var/dial-core/data` and `/var/dial-core/logs`. Everything Core prints is copied to `/var/dial-core/logs/core.log` (and stays on stdout); `aidial.log` holds only the request log. Core writes its data files `640` (owner `appuser`, gid 1001) whatever the umask, so the workspace container is added to group 1001 (`group_add` in `../docker-compose.yml`) to read them; the logs are `644`. The data files are binary (compressed), so use them to see which resources exist; read their content through the Core API. Config is read-only from `core/` and `settings/`. The Valkey password and Core's encryption secret and key are random: the one-shot `secrets-init` service writes them once into the `secrets` volume (nothing runs on the host). To change the Core version, edit the image tag in `../docker-compose.yml` and rebuild the container.

## Testing the catalog

The image contains the pinned resolver (build arg `RESOLVER_REF`, default 0.1.1) on `PATH`.

```bash
python scripts/validate.py
cd ci
ai-dial-catalog-resolver -c apply.yaml --apply --dry-run   # plan only
ai-dial-catalog-resolver -c apply.yaml --apply
curl -H "Api-Key: $CORE_API_KEY" $CORE_URL/v1/models/platform/<name>
```

Core allows only the `platform` bucket; check the models' `metadata.bucket` accordingly.
