# SPDX-License-Identifier: MIT
"""Summarize chronological task observations without network access."""
from collections import defaultdict
from datetime import datetime
import json
from math import isfinite
from pathlib import Path
from statistics import mean, median

from common import cli, confined, parser
from structure import require
from task_profile import measure, profile_log


COUNTERS = ("unauthorized_merges", "private_leaks", "unexpected_diffs", "stale_branches")
USAGE = ("input_tokens", "cached_input_tokens", "output_tokens", "read_bytes", "status_queries")


def delivery_log(log):
    return confined(log.with_suffix(".delivery.jsonl"), "build/000")


def instant(value):
    time = datetime.fromisoformat(value)
    require(time.tzinfo is not None, "Use ISO 8601 timestamps with offsets")
    return time


def delivery_sample(task, entry):
    """Join only observed milestones. Waiting intervals can overlap across attempts."""
    require(entry["schema_version"] == 1 and entry["category"].strip()
            and type(entry["pages"]) is int and entry["pages"] > 0, "Invalid delivery group")
    accepted, prepared, opened, ready, merged, finished = map(instant, (
        entry["accepted"], task["started"], entry["opened"], task["ready"],
        entry["merged"], entry["finished"]))
    first, final = entry["first"], entry["final"]
    start, result = instant(first["created"]), instant(first["completed"])
    success = instant(final["completed"])
    require(accepted <= prepared <= opened <= start <= result <= ready <= finished
            and opened <= instant(final["created"]) <= success <= merged <= finished
            and result <= success, "Inconsistent delivery chronology")
    require(first["conclusion"] in ("success", "failure", "timed_out")
            and (first["conclusion"] == "success") == task["first_pass"]
            and final["conclusion"] == "success" and final["head"] == entry["head"],
            "Inconsistent CI evidence")
    usage = entry["usage"]
    require(set(usage) <= set(USAGE) and all(type(n) is int and n >= 0 for n in usage.values()),
            "Use nonnegative integer counts for observed usage")
    require("cached_input_tokens" not in usage or
            ("input_tokens" in usage and usage["cached_input_tokens"] <= usage["input_tokens"]),
            "Cached input must be included in total input")
    if "input_tokens" in usage and "output_tokens" in usage:
        usage = dict(usage, total_tokens=usage["input_tokens"] + usage["output_tokens"])
    return dict(minutes=(merged - accepted).total_seconds() / 60,
                execution_seconds=(prepared - accepted).total_seconds(),
                preparation_seconds=(opened - prepared).total_seconds(),
                first_ci_seconds=(result - start).total_seconds(),
                pr_seconds=(merged - opened).total_seconds(),
                merge_wait_seconds=(merged - success).total_seconds(),
                post_merge_seconds=(finished - merged).total_seconds(),
                first_pass=task["first_pass"], interventions=task["interventions"], **usage)


def deliveries(rows, entries, profiles=()):
    tasks = {row["task_id"]: row for row in rows if "task_id" in row}
    pending = {}
    for profile in profiles:
        require(profile["task_id"] not in pending, "Duplicate task profile")
        pending[profile["task_id"]] = profile
    groups = defaultdict(list)
    workloads = defaultdict(lambda: defaultdict(list))
    for item in sorted(entries, key=lambda e: instant(e["merged"])):
        task = tasks.pop(item["task_id"], None)
        require(task is not None, "Duplicate delivery or missing task")
        group = (task["kind"], item["category"], item["schema_version"], item["pages"])
        sample = delivery_sample(task, item)
        profile = pending.pop(item["task_id"], None)
        if profile:
            sample.update(measure(profile, item))
            key = profile["toolchain"], profile["rounds"]
            workloads[group][key].append(sample)
        groups[group].append(sample)
    require(not pending, "Unmatched task profile")
    output = []
    for (kind, category, version, pages), samples in groups.items():
        stats = dict(kind=kind, category=category, schema_version=version, pages=pages,
                     total=delivery_summary(samples), change=None)
        key = kind, category, version, pages
        if key in workloads:
            stats["workloads"] = [dict(toolchain=tools, rounds=count, total=delivery_summary(group))
                                  for (tools, count), group in sorted(workloads[key].items())]
        if len(samples) >= 20:
            stats.update(baseline=delivery_summary(samples[:10]), latest=delivery_summary(samples[-10:]))
            stats["change"] = reductions(stats["baseline"], stats["latest"])
        output.append(stats)
    return output


def delivery_summary(samples):
    result = dict(tasks=len(samples), median_minutes=median(s["minutes"] for s in samples),
                  first_pass=mean(s["first_pass"] for s in samples),
                  mean_interventions=mean(s["interventions"] for s in samples))
    fields = {k for sample in samples for k in sample if k.endswith(("_seconds", "_tokens"))}
    for key in sorted(fields.union(USAGE, {"total_tokens"})):
        values = [s[key] for s in samples if key in s]
        result[key] = dict(observed=len(values), median=median(values) if values else None)
    return result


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
        rows = [json.loads(s) for s in args.log.read_text(encoding="utf-8").splitlines() if s.strip()]
        result["tasks"] = collect(rows)
        if args.log.absolute().is_relative_to(Path("build/000").absolute()):
            extra = delivery_log(args.log)
            if extra.is_file():
                lines = extra.read_text(encoding="utf-8").splitlines()
                profiles = profile_log(args.log)
                extra_lines = profiles.read_text(encoding="utf-8").splitlines() if profiles.exists() else []
                result["deliveries"] = deliveries(rows, (json.loads(s) for s in lines if s.strip()),
                                                   (json.loads(s) for s in extra_lines if s.strip()))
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
