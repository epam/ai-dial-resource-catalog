#!/usr/bin/env python3
"""Local lifecycle checks for update-model-status (no network).

  python .agents/skills/update-model-status/scripts/status.py due [--today YYYY-MM-DD]
  python .agents/skills/update-model-status/scripts/status.py date-ms YYYY-MM-DD

`due` lists what needs attention from the catalog alone: eos with a past endOfService (-> eol),
any model whose endOfService passed, models without a status label, eos/eol without published dates,
entries that contradict the status definitions (ga with a deprecationDate; eos whose deprecationDate is
still ahead; eol whose endOfService is still ahead), and models without updatedAt (those need a provider
page). It cannot tell whether the status matches the provider's own lifecycle page: that is the audit.
Exit 0 always; it only reports.
"""
import argparse
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "scripts"))
import _lib as L  # noqa: E402


def cmd_due(args) -> int:
    today = date.fromisoformat(args.today) if args.today else date.today()
    buckets: dict[str, list[str]] = {k: [] for k in (
        "eos_past_end_of_service", "ga_past_end_of_service", "no_status", "eos_eol_missing_dates",
        "ga_with_deprecationDate", "eos_deprecationDate_ahead", "eol_endOfService_ahead", "missing_updatedAt")}
    for m in L.load_models():
        end = m.spec.get("endOfService")
        past = isinstance(end, str) and date.fromisoformat(end) <= today
        if m.status is None:
            buckets["no_status"].append(m.name)
        if m.status == "eos" and past:
            buckets["eos_past_end_of_service"].append(f"{m.name} (endOfService {end})")
        if m.status == "ga" and past:
            buckets["ga_past_end_of_service"].append(f"{m.name} (endOfService {end})")
        if m.status in ("eos", "eol") and not (m.spec.get("deprecationDate") or end):
            buckets["eos_eol_missing_dates"].append(f"{m.name} [{m.status}]")
        dep = m.spec.get("deprecationDate")
        if m.status == "ga" and dep:
            buckets["ga_with_deprecationDate"].append(f"{m.name} (deprecationDate {dep}): ga means not deprecated")
        if m.status == "eos" and isinstance(dep, str) and date.fromisoformat(dep) > today:
            buckets["eos_deprecationDate_ahead"].append(f"{m.name} (deprecationDate {dep}): not deprecated yet, should be ga")
        if m.status == "eol" and isinstance(end, str) and date.fromisoformat(end) > today:
            buckets["eol_endOfService_ahead"].append(f"{m.name} (endOfService {end}): not removed yet, or the provider extended it")
        if "updatedAt" not in m.spec:
            buckets["missing_updatedAt"].append(m.name)
    print(f"today: {today}")
    for key, items in buckets.items():
        print(f"\n{key}: {len(items)}")
        for item in items:
            print(f"  {item}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    p = sub.add_parser("due")
    p.add_argument("--today")
    p.set_defaults(fn=cmd_due)
    p = sub.add_parser("date-ms")
    p.add_argument("date")
    p.set_defaults(fn=lambda a: print(L.date_to_ms(a.date)) or 0)
    args = ap.parse_args()
    return args.fn(args)


if __name__ == "__main__":
    sys.exit(main())
