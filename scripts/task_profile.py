# SPDX-License-Identifier: MIT
"""Optional, local task measurements. Never read client history or infer token counts."""
from collections import defaultdict
from datetime import datetime
import re

from common import confined
from structure import require


PHASES = {"development", "targeted", "tests", "evaluation", "proof", "preparation", "review"}
TOKENS = ("input_tokens", "cached_input_tokens", "output_tokens")


def profile_log(log):
    return confined(log.with_suffix(".profiles.jsonl"), "build/000")


def elapsed(intervals):
    """Wall time of a union. Include retries, counting overlapping work once."""
    seconds = 0
    end = None
    for start, stop in sorted(intervals):
        if end is None or stop > end:
            seconds += (stop - (max(start, end) if end else start)).total_seconds()
            end = stop
    return seconds


def tokens(usage):
    scope = usage["scope"]
    require(isinstance(usage.get("source"), str)
            and re.fullmatch(r"[a-zA-Z0-9._-]{1,64}", usage["source"]), "Expected a source label")
    allowed = {"scope", "source", "evaluation"}
    if scope == "unknown":
        require(usage.get("reason") in ("client-unavailable", "unattributed", "partial"),
                "Explain missing task usage")
        allowed.add("reason")
        parts = ()
    elif scope == "inclusive":
        parts = ("task",)
    else:
        require(scope == "separate", "Unknown usage scope")
        parts = ("primary", "children", "evaluation")
    require(set(usage) <= allowed.union(parts) and set(parts) <= set(usage),
            "Missing or overlapping usage components")
    for name in set(parts).union({"evaluation"} & set(usage)):
        row = usage[name]
        require(isinstance(row, dict) and set(row) == set(TOKENS)
                and all(type(n) is int and n >= 0 for n in row.values())
                and row["cached_input_tokens"] <= row["input_tokens"], "Invalid token counters")
    result = {}
    if parts:
        result = {key: sum(usage[name][key] for name in parts) for key in TOKENS}
        result["uncached_input_tokens"] = result["input_tokens"] - result["cached_input_tokens"]
        result["total_tokens"] = result["input_tokens"] + result["output_tokens"]
    if "evaluation" in usage:
        subset = usage["evaluation"]
        if scope == "inclusive":
            require(all(subset[k] <= result[k] for k in TOKENS)
                    and subset["input_tokens"] - subset["cached_input_tokens"] <= result["uncached_input_tokens"],
                    "Evaluation exceeds inclusive usage")
        result.update({"evaluation_" + k: subset[k] for k in TOKENS})
    return result


def measure(profile, delivery):
    require(set(profile) == {"task_id", "head", "toolchain", "rounds", "phases", "usage"}
            and profile["task_id"] == delivery["task_id"] and profile["head"] == delivery["head"],
            "Expected a profile for this task and PR head")
    require(re.fullmatch(r"[A-Za-z0-9.+_-]{1,96}", profile["toolchain"])
            and type(profile["rounds"]) is int and profile["rounds"] >= 0, "Invalid workload")
    require(not set(delivery["usage"]).intersection(TOKENS), "Task already has token observations")
    start, opened, finished = (datetime.fromisoformat(delivery[k]) for k in ("accepted", "opened", "finished"))
    intervals = defaultdict(list)
    pre = []
    require(isinstance(profile["phases"], list) and profile["phases"], "Provide measured intervals")
    for item in profile["phases"]:
        require(isinstance(item, list) and len(item) == 3 and item[0] in PHASES, "Invalid phase")
        left, right = map(datetime.fromisoformat, item[1:])
        require(left.tzinfo and right.tzinfo and start <= left < right <= finished,
                "Phase outside task or missing time zone")
        intervals[item[0]].append((left, right))
        if left < opened:
            pre.append((left, min(right, opened)))
    require(not profile["rounds"] or "evaluation" in intervals, "Missing evaluation interval")
    values = tokens(profile["usage"])
    values.update({f"phase_{name}_seconds": elapsed(spans) for name, spans in intervals.items()})
    values["measured_pre_pr_seconds"] = elapsed(pre)
    values["measured_seconds"] = elapsed(s for spans in intervals.values() for s in spans)
    return values
