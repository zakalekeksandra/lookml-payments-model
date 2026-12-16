"""Basic checks for the LookML files, runnable without a Looker instance.

1. Every .lkml file parses (using the open-source `lkml` parser).
2. Every view has exactly one primary key (needed for symmetric aggregates).
3. Every explore join declares a `relationship`.
4. Every ${view.field} reference points at a field that exists.

Usage: python scripts/check_lookml.py
"""
import glob
import re
import sys
from pathlib import Path

import lkml

ROOT = Path(__file__).resolve().parent.parent
files = sorted(glob.glob(str(ROOT / "**" / "*.lkml"), recursive=True))
problems = []
views = {}

for path in files:
    with open(path) as f:
        parsed = lkml.load(f)
    print(f"parsed  {Path(path).relative_to(ROOT)}")

    for view in parsed.get("views", []):
        fields = {}
        for kind in ("dimensions", "measures", "dimension_groups"):
            for field in view.get(kind, []):
                fields[field["name"]] = field
        views[view["name"]] = fields
        keys = [n for n, f in fields.items() if f.get("primary_key") == "yes"]
        if len(keys) != 1:
            problems.append(f"view {view['name']} has {len(keys)} primary keys")

    for explore in parsed.get("explores", []):
        for join in explore.get("joins", []):
            if "relationship" not in join:
                problems.append(f"join {join['name']} in explore {explore['name']} has no relationship")

for path in files:
    text = Path(path).read_text()
    for view, field in re.findall(r"\$\{(\w+)\.(\w+)\}", text):
        if view == "TABLE":
            continue
        known = views.get(view, {})
        # dimension_group fields are referenced as <group>_<timeframe>, e.g. created_date
        if field not in known and not any(field.startswith(g + "_") for g in known):
            problems.append(f"unknown reference ${{{view}.{field}}} in {Path(path).name}")

if problems:
    print("\nProblems found:")
    for p in problems:
        print(f"  - {p}")
    sys.exit(1)
print(f"\nAll checks passed ({len(files)} files, {len(views)} views).")
