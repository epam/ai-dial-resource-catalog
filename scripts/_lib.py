"""Shared helpers for scripts/validate.py, scripts/audit.py and the skill scripts.

Loading models, provider frontmatter, variant/twin grouping, price conversion and the
line-level YAML editor. Edits touch only the target lines (comments, quoting, key order and
blank lines are kept), so a patch produces a minimal diff.
"""
import re
from dataclasses import dataclass, field
from datetime import date, datetime, timezone
from decimal import Decimal
from pathlib import Path

from ruamel.yaml import YAML

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "catalog"
MODELS = CATALOG / "models"
PROVIDERS = ROOT / ".agents" / "skills" / "_providers"

PROVIDER_KEYS = ("prefix", "platform", "provider", "adapter", "baseUrl", "upstreams", "adapterRepo", "issueRepo")
ADAPTER_REPO_RE = re.compile(r"[\w.-]+/[\w.-]+")  # GitHub `owner/repo`, or `none`
MODEL_PROVIDER_URL_RE = re.compile(r"http://dial-model-provider/compat/[a-z]+")
UPSTREAM_RULES = ("none", "aws-compat", "gcp-extra-data")

# Key order of `labels` and `spec` (docs/model-format.md); used to place a key that is missing.
LABEL_ORDER = ("adapter", "capability", "modality", "status", "data_retention", "compatible_model_id")
SPEC_ORDER = (
    "type", "displayName", "displayVersion", "author", "provider", "deprecationDate", "endOfService",
    "updatedAt", "iconUrl", "description", "descriptionKeywords", "inputAttachmentTypes", "features",
    "defaults", "limits", "pricing", "baseUrl", "overrideName", "interfaces", "upstreams", "userRoles",
    "defaultHeaders", "interceptors",
)
STATUS_ORDER = ("ga", "eos", "eol")


def _reader() -> YAML:
    """Parse as the resolver does: YAML 1.2, duplicate keys rejected, `2026-04-24` kept a string."""
    yaml = YAML(typ="safe")
    yaml.version = (1, 2)
    yaml.constructor.add_constructor(
        "tag:yaml.org,2002:timestamp", lambda loader, node: loader.construct_scalar(node)
    )
    return yaml


YAML_READER = _reader()


class Unsupported(Exception):
    """The request is outside what a script handles; the agent does it by hand (exit code 2)."""


# --- provider files -----------------------------------------------------------------------------

def load_providers(errors: list[str]) -> dict[str, dict]:
    """Read the YAML frontmatter of every `_providers/*.md` file, keyed by prefix."""
    providers: dict[str, dict] = {}
    for path in sorted(PROVIDERS.glob("*.md")):
        rel = path.relative_to(ROOT)
        parts = path.read_text().split("---\n", 2)
        if len(parts) < 3 or parts[0].strip():
            errors.append(f"{rel}: missing YAML frontmatter")
            continue
        meta = YAML_READER.load(parts[1])
        if not isinstance(meta, dict):
            errors.append(f"{rel}: frontmatter is not a mapping")
            continue
        missing = [k for k in PROVIDER_KEYS if k not in meta]
        if missing:
            errors.append(f"{rel}: frontmatter lacks {missing}")
            continue
        if meta["upstreams"] not in UPSTREAM_RULES:
            errors.append(f"{rel}: upstreams must be one of {UPSTREAM_RULES}")
            continue
        if meta["adapterRepo"] != "none" and not (isinstance(meta["adapterRepo"], str) and ADAPTER_REPO_RE.fullmatch(meta["adapterRepo"])):
            errors.append(f"{rel}: adapterRepo must be GitHub owner/repo or none")
            continue
        if meta["issueRepo"] != "none" and not (isinstance(meta["issueRepo"], str) and ADAPTER_REPO_RE.fullmatch(meta["issueRepo"])):
            errors.append(f"{rel}: issueRepo must be GitHub owner/repo or none")
            continue
        placeholder_urls = [meta["baseUrl"], *(meta.get("altBaseUrls") or {})]
        if not all(isinstance(u, str) and MODEL_PROVIDER_URL_RE.fullmatch(u) for u in placeholder_urls):
            errors.append(f"{rel}: baseUrl and altBaseUrls must be http://dial-model-provider/compat/<adapter>")
            continue
        if meta["prefix"] in providers:
            errors.append(f"{rel}: duplicate prefix {meta['prefix']!r}")
            continue
        providers[meta["prefix"]] = meta
    return providers


# --- models -------------------------------------------------------------------------------------

@dataclass
class Model:
    path: Path
    lines: list[str]
    doc: dict = field(default_factory=dict)

    @property
    def name(self) -> str:
        return self.path.stem

    @property
    def prefix(self) -> str:
        return self.name.split(".", 1)[0]

    @property
    def spec(self) -> dict:
        return self.doc.get("spec") or {}

    @property
    def labels(self) -> dict:
        return self.doc.get("labels") or {}

    @property
    def override(self) -> str | None:
        return self.spec.get("overrideName")

    @property
    def status(self) -> str | None:
        return self.labels.get("status")

    def text(self) -> str:
        return "".join(self.lines)

    def reload(self) -> None:
        self.doc = YAML_READER.load(self.text())


def read_lines(path: Path) -> list[str]:
    return path.read_text().splitlines(keepends=True)


def load_models() -> list[Model]:
    """Every `kind: Model` file in catalog/models, parsed; unparsable files are skipped (validate.py reports them)."""
    models = []
    for path in sorted(MODELS.glob("*.yaml")):
        lines = read_lines(path)
        try:
            doc = YAML_READER.load("".join(lines))
        except Exception:
            continue
        if isinstance(doc, dict) and doc.get("kind") == "Model":
            models.append(Model(path, lines, doc))
    return models


def twin_map(models: list[Model]) -> dict[str, str]:
    """`dial.*` name -> its `azure.*` counterpart. The twins' overrideNames differ, so they are paired by
    (displayName, displayVersion); a dial file with no unique azure match has no twin (reported by the caller)."""
    azure: dict[tuple, list[str]] = {}
    for m in models:
        if m.prefix == "azure":
            azure.setdefault((m.spec.get("displayName"), m.spec.get("displayVersion")), []).append(m.name)
    out = {}
    for m in models:
        if m.prefix == "dial":
            hits = azure.get((m.spec.get("displayName"), m.spec.get("displayVersion")), [])
            if len(hits) == 1:
                out[m.name] = hits[0]
    return out


def components(models: list[Model]) -> list[list[Model]]:
    """Variant groups: files sharing an `overrideName`, joined with their DIAL twins."""
    parent = {m.name: m.name for m in models}

    def find(x: str) -> str:
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    def union(a: str, b: str) -> None:
        parent[find(a)] = find(b)

    first: dict[tuple, str] = {}
    for m in models:
        if m.override is not None:
            key = (m.prefix, m.override)  # variants share the override name inside one prefix
            if key in first:
                union(m.name, first[key])
            else:
                first[key] = m.name
    for dial, az in twin_map(models).items():
        union(dial, az)
    buckets: dict[str, list[Model]] = {}
    for m in models:
        buckets.setdefault(find(m.name), []).append(m)
    return list(buckets.values())


# --- group-wide consistency (variants and twins) ------------------------------------------------

# Fields that must be identical across a variant group (and across a DIAL twin and its azure file).
GROUP_FIELDS = (
    ("displayName", lambda m: m.spec.get("displayName")),
    ("limits", lambda m: m.spec.get("limits")),
    ("pricing", lambda m: m.spec.get("pricing")),
    ("status", lambda m: m.labels.get("status")),
    ("deprecationDate", lambda m: m.spec.get("deprecationDate")),
    ("endOfService", lambda m: m.spec.get("endOfService")),
    ("updatedAt", lambda m: m.spec.get("updatedAt")),
)


def group_drift(models: list[Model]) -> list[tuple[str, str]]:
    """(code, message) for every group whose members disagree on a shared field."""
    out = []
    for comp in components(models):
        if len(comp) < 2:
            continue
        for fname, get in GROUP_FIELDS:
            values = {m.name: get(m) for m in comp}
            if len({repr(v) for v in values.values()}) > 1:
                names = ", ".join(sorted(values))
                for m in comp:
                    out.append((m.name, f"{fname} differs within the variant/twin group [{names}] [group.{fname}]"))
                break  # one message per field is enough; report the first differing field per group
    return out


# --- values: dates, prices ---------------------------------------------------------------------

def date_to_ms(value: str) -> int:
    """`2026-06-01` -> epoch ms at UTC midnight."""
    d = date.fromisoformat(value)
    return int(datetime(d.year, d.month, d.day, tzinfo=timezone.utc).timestamp() * 1000)


def ms_to_date(ms: int) -> str:
    return datetime.fromtimestamp(ms / 1000, tz=timezone.utc).strftime("%Y-%m-%d")


def per1m_to_token(value) -> str:
    """USD per 1M tokens (number or string) -> the per-token string the catalog stores."""
    d = Decimal(str(value)) / Decimal(1_000_000)
    return format(d.normalize(), "f") if d != 0 else "0"


def token_to_per1m(value: str) -> str:
    d = Decimal(str(value)) * Decimal(1_000_000)
    return format(d.normalize(), "f") if d != 0 else "0"


def price_summary(price) -> str:
    """A price in USD per 1M tokens; a conditional price as `[field op value: if-true | if-false]`."""
    if isinstance(price, str):
        return token_to_per1m(price)
    if isinstance(price, dict) and {"test", "ifTrue", "ifFalse"} <= set(price):
        t = price["test"]
        return f"[{t.get('field')}{t.get('operator')}{t.get('value')}: {price_summary(price['ifTrue'])} | {price_summary(price['ifFalse'])}]"
    return repr(price)


# --- line-level YAML editor ---------------------------------------------------------------------

def _indent(line: str) -> int:
    return len(line) - len(line.lstrip(" "))


def _is_blank(line: str) -> bool:
    return not line.strip()


def _block_end(lines: list[str], idx: int, upto: int) -> int:
    """Index after the block that starts at the key line `idx`: following lines indented deeper (or blank),
    minus trailing blank lines."""
    base = _indent(lines[idx])
    end = idx + 1
    while end < upto and (_is_blank(lines[end]) or _indent(lines[end]) > base):
        end += 1
    while end > idx + 1 and _is_blank(lines[end - 1]):
        end -= 1
    return end


def find_key(lines: list[str], path: list[str]) -> tuple[int, int] | None:
    """(start, end) line range of the key at `path` (a list of keys); start is the key line."""
    lo, hi = 0, len(lines)
    rng = None
    for depth, key in enumerate(path):
        indent = 2 * depth
        pat = re.compile(rf"^ {{{indent}}}{re.escape(key)}:(\s|$)")
        found = next((i for i in range(lo, hi) if pat.match(lines[i])), None)
        if found is None:
            return None
        rng = (found, _block_end(lines, found, hi))
        lo, hi = found + 1, rng[1]
    return rng


_VALUE_RE = re.compile(r"""^(?P<head>\s*[^:\s][^:]*:\s*)(?P<val>"(?:[^"\\]|\\.)*"|'(?:[^']|'')*'|[^#]*?)(?P<comment>\s+#.*)?\s*$""")


def render_scalar(value) -> str:
    """A YAML scalar as the catalog writes it: ints plain, strings plain unless YAML would read another type."""
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, (int, float)):
        return str(value)
    s = str(value)
    if re.fullmatch(r"[\d.+:/_eE-]+", s) or any(c in s for c in "\n\r\t") or s == "" or s[0] in "!&*-?:,[]{}#|>@`\"'%" or ": " in s or " #" in s or s.endswith(":"):
        needs_quote = True
    else:
        needs_quote = YAML_READER.load(f"x: {s}") != {"x": s}
    if needs_quote:
        return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
    return s


def set_scalar(lines: list[str], path: list[str], rendered: str) -> bool:
    """Replace the scalar value of an existing one-line key, keeping a trailing comment. False if the key is missing."""
    rng = find_key(lines, path)
    if rng is None:
        return False
    start, end = rng
    if end - start != 1:
        raise Unsupported(f"{'.'.join(path)} is a block, not a scalar")
    m = _VALUE_RE.match(lines[start].rstrip("\n"))
    if m is None:
        raise Unsupported(f"cannot parse line {start + 1}: {lines[start].rstrip()}")
    lines[start] = f"{m['head']}{rendered}{m['comment'] or ''}\n"
    return True


def delete_key(lines: list[str], path: list[str]) -> bool:
    rng = find_key(lines, path)
    if rng is None:
        return False
    del lines[rng[0]:rng[1]]
    return True


def replace_block(lines: list[str], path: list[str], new_lines: list[str]) -> bool:
    rng = find_key(lines, path)
    if rng is None:
        return False
    lines[rng[0]:rng[1]] = new_lines
    return True


def insert_key(lines: list[str], parent: str, key: str, new_lines: list[str]) -> None:
    """Insert a missing `labels`/`spec` child in the documented key order."""
    order = {"labels": LABEL_ORDER, "spec": SPEC_ORDER}[parent]
    prange = find_key(lines, [parent])
    if prange is None:
        raise Unsupported(f"no {parent} block")
    pos = order.index(key)
    later_keys, earlier_keys = order[pos + 1:], order[:pos]
    for k in later_keys:  # insert before the first existing later key
        r = find_key(lines, [parent, k])
        if r is not None:
            lines[r[0]:r[0]] = new_lines
            return
    for k in reversed(earlier_keys):  # else after the last existing earlier key
        r = find_key(lines, [parent, k])
        if r is not None:
            lines[r[1]:r[1]] = new_lines
            return
    lines[prange[1]:prange[1]] = new_lines


def render_price(key: str, value: dict | str, indent: int) -> list[str]:
    """`prompt: "0.000005"` or a conditional block, from a per-token string or {test, ifTrue, ifFalse} (branches per token)."""
    pad = " " * indent
    if isinstance(value, str):
        return [f'{pad}{key}: "{value}"\n']
    t = value["test"]
    op = t["operator"]
    op_text = op if op == "==" else f'"{op}"'
    out = [
        f"{pad}{key}:\n", f"{pad}  test:\n",
        f"{pad}    field: {t['field']}\n", f"{pad}    operator: {op_text}\n", f"{pad}    value: {render_scalar(t['value'])}\n",
    ]
    for branch in ("ifTrue", "ifFalse"):
        b = value[branch]
        if not isinstance(b, str):
            raise Unsupported("nested conditional prices are edited by hand")
        out.append(f'{pad}  {branch}: "{b}"\n')
    return out
