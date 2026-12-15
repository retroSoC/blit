# SPDX-License-Identifier: MIT
"""Summarize manually supplied, chronological task observations without network access."""
from collections import defaultdict
import json
from math import isfinite
from pathlib import Path
from statistics import mean, median

from common import cli, parser
from structure import require


COUNTERS = ("unauthorized_merges", "private_leaks", "unexpected_diffs", "stale_branches")


def summary(rows):
    result = dict(tasks=len(rows), median_minutes=median(r["minutes"] for r in rows),
                  first_pass=mean(r["first_pass"] for r in rows),
                  mean_interventions=mean(r["interventions"] for r in rows))
    for key in COUNTERS:
        result[key] = sum(r[key] for r in rows)
    return result


def reductions(baseline, latest):
    def reduction(field):
        before = baseline[field]
        return (before - latest[field]) / before if before else None
    return dict(median_minutes_reduction=reduction("median_minutes"),
                interventions_reduction=reduction("mean_interventions"),
                first_pass_change=latest["first_pass"] - baseline["first_pass"])


def collect(rows):
    groups = defaultdict(list)
    seen = set()
    for r in rows:
        require(isinstance(r["kind"], str) and r["kind"].strip() and type(r["first_pass"]) is bool and
                type(r["minutes"]) in (int, float) and isfinite(r["minutes"]) and r["minutes"] >= 0,
                "Invalid task record")
        if "task_id" in r:
            key = r["task_id"]
            require(isinstance(key, str) and key.strip() and key not in seen, "Duplicate or invalid task ID")
            seen.add(key)
        for key in ("interventions", *COUNTERS):
            require(type(r[key]) is int and r[key] >= 0, "Expected nonnegative counts")
        groups[r["kind"]].append(r)
    result = {}
    for kind, group in groups.items():
        base = summary(group[:10]) if len(group) >= 10 else None
        latest = summary(group[-10:]) if len(group) >= 20 else None
        result[kind] = dict(total=summary(group), baseline=base, latest=latest,
                            needed_for_baseline=max(0, 10 - len(group)),
                            needed_for_comparison=max(0, 20 - len(group)),
                            change=reductions(base, latest) if latest else None)
    return result


CASE_TYPES = ("explicit", "implicit", "failure", "boundary")
TARGET = 0.90


def evaluate(scores, cases):
    require(isinstance(scores, dict) and set(scores) == set(cases) and len(cases) == 5,
            "Supply scores for all five skills")
    failed = []
    rates = {}
    for name, prompts in cases.items():
        verdicts = scores[name]
        require(isinstance(verdicts, list) and len(verdicts) == len(prompts) == len(CASE_TYPES)
                and all(type(v) is bool for v in verdicts), f"Invalid scores for {name}")
        rates[name] = mean(verdicts)
        for category, passed in zip(CASE_TYPES, verdicts):
            if not passed:
                failed.append({"skill": name, "case": category})
    total = len(cases) * len(CASE_TYPES)
    rate = (total - len(failed)) / total
    boundary = [f["skill"] for f in failed if f["case"] == "boundary"]
    return dict(skill_pass_rate=rate, evaluated=total, passed=total - len(failed),
                by_skill=rates, failed_cases=failed, boundary_failures=boundary,
                accepted=rate >= TARGET and not boundary)


def main(args):
    result = {}
    if args.log:
        result["tasks"] = collect(json.loads(s) for s in args.log.read_text(encoding="utf-8").splitlines() if s.strip())
    if args.evals:
        scores = json.loads(args.evals.read_text(encoding="utf-8"))
        skills = json.loads(Path("tests/skill_cases.json").read_text(encoding="utf-8"))
        result.update(evaluate(scores, skills))
    require(result, "Pass --log or --evals")
    return dict(message=json.dumps(result, indent=2), exit_code=0 if result.get("accepted", True) else 1, **result)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--log", type=Path)
    p.add_argument("--evals", type=Path)
    cli(p, main)
