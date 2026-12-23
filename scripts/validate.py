#!/usr/bin/env python3
"""Validate every catalog/**/*.yaml document against the resolver's public schema for its kind.

Schemas come from `ai-dial-catalog-resolver --print-schema <kind>` (or `--schema-dir DIR` holding
<kind>.json). They do not reject unknown properties, so top-level and `spec` keys they do not list
are reported here. A kind without a public schema (ApplicationTypeSchema, whose `spec` is itself a
JSON Schema) gets only the envelope checks. For Models, besides the JSON Schema, checks what the resolver relies on: `name` equals the
file name, and (kind, name) is unique. Also checks the repo conventions: labels,
provider/adapter pairing, the `baseUrl` placeholder, `interfaces` and `upstreams` rules, which
come from the frontmatter of `.agents/skills/_providers/<prefix>.md`. Exits
non-zero on any problem.
"""
import json
import argparse
import re
import subprocess
import sys
from datetime import date
from pathlib import Path

from jsonschema import Draft202012Validator
from ruamel.yaml.error import YAMLError

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lib import CATALOG, PROVIDERS, ROOT, YAML_READER, group_drift, load_models, load_providers  # noqa: E402

RESOLVER = "ai-dial-catalog-resolver"

REQUIRED_LABELS = ("adapter", "capability", "modality", "status")
DATE_FIELDS = ("deprecationDate", "endOfService")  # optional, ISO `YYYY-MM-DD` strings in spec
REQUIRED_SPEC = ("type", "displayName", "author", "provider", "overrideName")
BASE_URL_COMMENT = "# placeholder, set per environment"
KINDS_WITHOUT_SCHEMA = ("ApplicationTypeSchema",)

# Interfaces served by the model-provider plugin (epam/ai-dial-model-provider-plugin) instead of an adapter
# behind `baseUrl`: interface -> the `labels.adapter` whose plugin entry serves it. Such an interface is
# `{baseUrl: dial-plugin://model-provider-<adapter>[, features: {...}]}` (camelCase like every catalog key; Core reads
# `baseUrl` and `base_url` alike), never `mode`; `<adapter>` is the
# last segment of the provider file's `baseUrl` (`openai`, `vertexai`), the entry name the plugin README uses.
PLUGIN_INTERFACES = {"openaiDecisions": "openai", "typesafeSystemOne": "openai", "geminiDecisions": "vertex"}
PLUGIN_URL_PREFIX = "dial-plugin://model-provider-"
PLUGIN_FEATURES = {"openaiDecisions": ("autoCachingSupported",)}  # interface -> allowed boolean `features` keys


# Document kind -> the resolver's `--print-schema` name. Kinds not listed have no public schema.
SCHEMA_KINDS = {
    "Model": "model", "Role": "role", "Key": "key", "Route": "route", "Application": "application",
    "ToolSet": "toolset", "Interceptor": "interceptor", "Translator": "translator", "Alias": "alias",
}
_SCHEMAS: dict[str, dict] = {}


def load_schema(kind: str, schema_dir: str | None) -> dict | None:
    """The public schema of a document kind: from --schema-dir, else printed by the pinned resolver."""
    name = SCHEMA_KINDS.get(kind)
    if name is None:
        return None
    if name not in _SCHEMAS:
        if schema_dir:
            _SCHEMAS[name] = json.loads((Path(schema_dir) / f"{name}.json").read_text())
        else:
            out = subprocess.run(
                [RESOLVER, "--print-schema", name], capture_output=True, text=True, check=True
            )
            _SCHEMAS[name] = json.loads(out.stdout)
    return _SCHEMAS[name]


def unknown_keys(doc: dict, schema: dict) -> list[str]:
    """Keys the public schema does not list, at the top level and in `spec` (it does not reject them)."""
    props = schema.get("properties", {})
    out = [f"{key}" for key in doc if key not in props]
    spec_props = props.get("spec", {}).get("properties", {})
    if isinstance(doc.get("spec"), dict):
        out += [f"spec.{key}" for key in doc["spec"] if key not in spec_props]
    return out


PRICE_TEST_OPERATORS = ("==", "!=", ">", "<", ">=", "<=")


def check_price(path: str, value) -> list[tuple[str, str]]:
    """A price is a quoted string, or a conditional `{test, ifTrue, ifFalse}` whose branches are prices."""
    if isinstance(value, str):
        return []
    if not isinstance(value, dict):
        return [("pricing.type", f"{path} must be a quoted string or a conditional price")]
    out: list[tuple[str, str]] = []
    extra = sorted(set(value) - {"test", "ifTrue", "ifFalse"})
    if extra or set(value) != {"test", "ifTrue", "ifFalse"}:
        out.append(("pricing.conditional", f"{path} must have exactly test, ifTrue and ifFalse (got {sorted(value)})"))
        return out
    test = value["test"]
    if (
        not isinstance(test, dict)
        or set(test) != {"field", "operator", "value"}
        or not isinstance(test["field"], str)
        or test["operator"] not in PRICE_TEST_OPERATORS
        or isinstance(test["value"], bool)
        or not isinstance(test["value"], (int, float, str))
        or test["value"] == ""
    ):
        out.append(
            ("pricing.test", f"{path}.test must be {{field: str, operator: one of {', '.join(PRICE_TEST_OPERATORS)}, value: number or non-empty string}}")
        )
    for branch in ("ifTrue", "ifFalse"):
        out.extend(check_price(f"{path}.{branch}", value[branch]))
    return out


def check_conventions(doc: dict, text: str, stem: str, provider: dict | None) -> list[tuple[str, str]]:
    """Return (code, message) pairs for the repo conventions beyond the JSON Schema."""
    out: list[tuple[str, str]] = []
    labels = doc.get("labels") or {}
    spec = doc.get("spec") or {}
    for key in REQUIRED_LABELS:
        if labels.get(key) is None:
            out.append((f"label.{key}", f"missing label {key}"))
    if labels.get("status") is not None and labels["status"] not in ("ga", "eos", "eol"):
        out.append(("status.value", "labels.status must be ga|eos|eol"))
    if labels.get("data_retention") is not None and labels["data_retention"] != "required":
        out.append(("label.data_retention", "labels.data_retention must be 'required' (omit the label when the model card documents no requirement)"))
    dates = {}
    for key in DATE_FIELDS:
        if key not in spec:
            continue
        value = spec[key]
        try:
            if not isinstance(value, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", value):
                raise ValueError
            dates[key] = date.fromisoformat(value)
        except ValueError:
            out.append((f"spec.{key}", f"spec.{key} must be a quoted YYYY-MM-DD date"))
    if "updatedAt" in spec and (not isinstance(spec["updatedAt"], int) or isinstance(spec["updatedAt"], bool) or spec["updatedAt"] < 0):
        out.append(("spec.updatedAt", "spec.updatedAt must be an integer epoch ms (UTC midnight)"))
    if isinstance(spec.get("updatedAt"), int) and not isinstance(spec["updatedAt"], bool) and spec["updatedAt"] >= 0 and spec["updatedAt"] % 86_400_000:
        out.append(("spec.updatedAt.midnight", "spec.updatedAt must be epoch ms at UTC midnight (a multiple of 86400000)"))
    if len(dates) >= 2 and "deprecationDate" in dates and "endOfService" in dates and dates["deprecationDate"] > dates["endOfService"]:
        out.append(("spec.dates", "spec.deprecationDate must not be after spec.endOfService"))
    for key in REQUIRED_SPEC:
        if spec.get(key) is None:
            out.append((f"spec.{key}", f"missing spec.{key}"))
    if spec.get("provider") is not None and spec["provider"] not in ("aws", "gcp", "azure", "dial"):
        out.append(("spec.provider", "spec.provider must be aws|gcp|azure|dial"))
    if spec.get("type") not in (None, "chat", "embedding", "moderation", "transcription"):
        out.append(("spec.type", "spec.type must be chat|embedding|moderation|transcription"))
    if spec.get("displayVersion") is not None and not isinstance(spec["displayVersion"], str):
        out.append(("displayVersion", 'displayVersion must be a string (quote "001", "1.0", dates)'))
    pricing = spec.get("pricing")
    if pricing is None:
        out.append(("pricing.missing", "missing spec.pricing"))
    else:
        for key, value in pricing.items():
            if key != "unit":
                out.extend(check_price(f"pricing.{key}", value))
        if spec.get("type") == "embedding" and "completion" in pricing:
            out.append(("pricing.embedding", "embedding models have no pricing.completion"))
    if "# TODO" in text:
        out.append(("todo", "file still has a '# TODO' marker from `audit.py scaffold`; replace it with the model's official value"))
    for key in ("endpoint", "responsesEndpoint"):
        if key in spec:
            out.append((key, f"spec.{key} is not used in the catalog; use baseUrl and interfaces"))
    interfaces = spec.get("interfaces") or {}
    plugin = {name: cfg for name, cfg in interfaces.items() if name in PLUGIN_INTERFACES}
    plugin_only = bool(interfaces) and len(plugin) == len(interfaces)  # e.g. a Decisions-only model: no chat completions
    wanted = "openaiEmbeddings" if spec.get("type") == "embedding" else "openaiChatCompletions"
    if wanted not in interfaces and not plugin_only:
        out.append(("interfaces.required", f"interfaces must contain {wanted} (unless every interface is one of {', '.join(PLUGIN_INTERFACES)})"))
    if spec.get("type") == "embedding" and set(interfaces) - {"openaiEmbeddings"}:
        out.append(("interfaces.embedding", "embedding models take only openaiEmbeddings"))
    for name, cfg in interfaces.items():
        if name not in plugin and cfg != {"mode": "passthrough"}:
            out.append(("interfaces.mode", f"interfaces.{name} must be exactly {{mode: passthrough}}"))
    if provider is None:
        return out
    # `altBaseUrls` (optional provider frontmatter): {placeholder: adapter} for other accepted
    # placeholders, e.g. the ai-dial-model-provider `/compat/<adapter>` paths
    allowed_urls = {provider["baseUrl"]: provider["adapter"], **(provider.get("altBaseUrls") or {})}
    adapter = allowed_urls.get(spec.get("baseUrl"), provider["adapter"])
    if (spec.get("provider"), labels.get("adapter")) != (provider["platform"], adapter):
        out.append(("pairing", f"spec.provider/labels.adapter should be {provider['platform']}/{adapter}"))
    if plugin_only:
        # every interface carries its own plugin `baseUrl`, so a model-level baseUrl has nothing to serve
        if "baseUrl" in spec:
            out.append(("baseUrl", "a model with only plugin interfaces has no baseUrl (each interface has its own baseUrl)"))
    elif spec.get("baseUrl") not in allowed_urls:
        out.append(("baseUrl", f"baseUrl should be one of {list(allowed_urls)} (a placeholder)"))
    elif f"  baseUrl: {spec['baseUrl']} {BASE_URL_COMMENT}\n" not in text:
        out.append(("baseUrl.comment", f"baseUrl line must end with '{BASE_URL_COMMENT}'"))
    plugin_url = PLUGIN_URL_PREFIX + provider["baseUrl"].rsplit("/", 1)[1]
    for name, cfg in plugin.items():
        cfg = cfg if isinstance(cfg, dict) else {}
        if adapter != PLUGIN_INTERFACES[name]:
            out.append(("interfaces.plugin.adapter", f"interfaces.{name} is served for labels.adapter {PLUGIN_INTERFACES[name]}, not {adapter}"))
        if cfg.get("baseUrl") != plugin_url:
            out.append(("interfaces.plugin.baseUrl", f"interfaces.{name}.baseUrl must be {plugin_url}"))
        features = cfg.get("features")
        if set(cfg) - {"baseUrl", "features"} or (features is not None and (
            not isinstance(features, dict)
            or set(features) - set(PLUGIN_FEATURES.get(name, ()))
            or not all(isinstance(v, bool) for v in features.values())
        )):
            out.append(("interfaces.plugin.keys", f"interfaces.{name} takes only baseUrl and features ({', '.join(PLUGIN_FEATURES.get(name, ())) or 'none'}: booleans)"))
    upstreams = spec.get("upstreams") or []
    rule = provider["upstreams"]
    compat_label = labels.get("compatible_model_id")
    if compat_label is not None:
        # The label marks a model the adapter does not list natively; it mirrors the upstream value.
        values = {(up.get("extraData") or {}).get("compatible_model_id") for up in upstreams if isinstance(up, dict)}
        if not isinstance(compat_label, str) or not compat_label:
            out.append(("label.compatible_model_id", "labels.compatible_model_id must be a non-empty string"))
        elif values != {compat_label}:
            out.append(("label.compatible_model_id", "labels.compatible_model_id must equal extraData.compatible_model_id of every upstream"))
    if rule == "none" and upstreams:
        out.append(("upstreams", "upstreams must be [] for this provider"))
    if adapter == "openai" and rule == "aws-compat":
        # ai-dial-model-provider /compat/openai routes by the upstream URL: a Bedrock runtime endpoint,
        # or a Bedrock Mantle endpoint for models the Bedrock adapter cannot serve (no bedrock-runtime)
        for up in upstreams:
            if set(up) != {"endpoint"} or not re.fullmatch(
                r"https://bedrock-runtime\.[a-z0-9-]+\.amazonaws\.com/openai/v1/chat/completions"
                r"|https://bedrock-mantle\.[a-z0-9-]+\.api\.aws/(openai/)?v1/chat/completions",
                str(up.get("endpoint")),
            ):
                out.append(("upstreams.openai", "openai-adapter aws upstream must be only a bedrock-runtime /openai/v1/chat/completions or a bedrock-mantle (/openai)/v1/chat/completions endpoint"))
        return out
    for up in upstreams if rule != "none" else []:
        if "endpoint" in up:
            out.append(("upstreams.endpoint", "upstream must not set endpoint"))
        extra = up.get("extraData") or {}
        if rule == "aws-compat" and (set(up) != {"extraData"} or set(extra) - {"compatible_model_id", "region"} or (compat_label is not None and extra.get("compatible_model_id") is None) or not extra):
            out.append(("upstreams.aws", "aws upstream must be only extraData with region and, while the adapter does not list the model, compatible_model_id"))
        region = (up.get("extraData") or {}).get("region") if rule == "aws-compat" else None
        if region is not None and not re.fullmatch(r"[a-z]{2}(-[a-z]+)+-[0-9]+", str(region)):
            out.append(("upstreams.region", "extraData.region must be an AWS region such as us-east-2"))
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--schema-dir", help="directory of <kind>.json schemas; default: `ai-dial-catalog-resolver --print-schema <kind>`")
    schema_dir = parser.parse_args().schema_dir
    seen: dict[tuple[str, str], Path] = {}
    errors: list[str] = []
    providers = load_providers(errors)

    for path in sorted(p for pat in ("*.yaml", "*.yml") for p in CATALOG.rglob(pat) if not any(part.startswith(".") for part in p.relative_to(CATALOG).parts)):
        rel = path.relative_to(ROOT)
        text = path.read_text()
        try:
            doc = YAML_READER.load(text)
        except YAMLError as err:
            errors.append(f"{rel}: not valid YAML: {str(err).splitlines()[0]}")
            continue
        if not isinstance(doc, dict):
            errors.append(f"{rel}: not a mapping")
            continue
        kind = doc.get("kind")
        schema = load_schema(kind, schema_dir) if isinstance(kind, str) else None
        if schema is not None:
            for err in sorted(Draft202012Validator(schema).iter_errors(doc), key=lambda e: list(e.path)):
                where = ".".join(str(p) for p in err.path) or "<root>"
                errors.append(f"{rel}: {where}: {err.message}")
            for key in unknown_keys(doc, schema):
                errors.append(f"{rel}: unknown key {key} (not in the resolver's {SCHEMA_KINDS[kind]} schema)")
        elif kind not in KINDS_WITHOUT_SCHEMA:
            errors.append(f"{rel}: unsupported kind {kind!r}")
        if doc.get("apiVersion") != "catalog.dialx.ai/v1alpha1":
            errors.append(f"{rel}: apiVersion must be catalog.dialx.ai/v1alpha1")
        if doc.get("name") != path.stem:
            errors.append(f"{rel}: name {doc.get('name')!r} does not match file name")
        if (doc.get("metadata") or {}).get("path") != path.stem:
            errors.append(f"{rel}: metadata.path must equal the file name {path.stem}")
        key = (kind, doc.get("name"))
        if key in seen:
            errors.append(f"{rel}: duplicate {key}, also in {seen[key].relative_to(ROOT)}")
        seen[key] = path
        if kind != "Model":
            continue
        prefix = path.stem.split(".", 1)[0]
        provider = providers.get(prefix)
        if provider is None:
            errors.append(f"{rel}: no provider file {PROVIDERS.relative_to(ROOT)}/{prefix}.md")
        for code, message in check_conventions(doc, text, path.stem, provider):
            errors.append(f"{rel}: {message} [{code}]")

    # Variant groups and DIAL twins must agree on displayName, limits, pricing, status, dates and updatedAt.
    for name, message in group_drift(load_models()):
        errors.append(f"catalog/models/{name}.yaml: {message}")

    # Time-dependent, so reported but not failing: run `update-model-status/scripts/status.py due`.
    today = date.today().isoformat()
    for model in load_models():
        end = model.spec.get("endOfService")
        if isinstance(end, str) and end <= today and model.status != "eol":
            print(f"warning: {model.name}: endOfService {end} has passed but status is {model.status}", file=sys.stderr)

    for e in errors:
        print(e, file=sys.stderr)
    print(f"{len(seen)} documents checked, {len(errors)} problem(s)")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
