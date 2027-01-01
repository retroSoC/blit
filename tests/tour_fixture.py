# SPDX-License-Identifier: MIT
"""Construct the last pre-tour plan for compatibility checks."""


def before_tour(issue):
    rows = issue["articles"]
    rows[1].pop("index_style", None)
    group = [r for r in rows if r.get("project_group") == "external"]
    count = sum(row["pages"] + row.get("tour_guide", {}).get("pages", 0) for row in group)
    end = group[-1]["page"] + group[-1]["pages"]
    rows[:] = [row for row in rows if row not in group]
    for row in rows:
        if row["page"] >= end:
            row["page"] -= count
    issue["expected_pages"] -= count
