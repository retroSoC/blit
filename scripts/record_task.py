# SPDX-License-Identifier: MIT
"""Record first CI results locally. Audit or complete a delivery with read-only gh queries."""
from datetime import datetime, timezone
import json
from pathlib import Path
import re
import subprocess
from uuid import uuid4

from common import cli, confined, parser
from metrics import collect, COUNTERS, delivery_log, delivery_sample, instant, USAGE
from publish import writer
from structure import require
from task_profile import measure, profile_log


def append(path, prior, row):
    temp = path.with_name(f".{uuid4().hex}.tmp")
    try:
        with temp.open("x", encoding="utf-8", newline="\n") as handle:
            handle.write(prior)
            if prior and not prior.endswith("\n"):
                handle.write("\n")
            handle.write(json.dumps(row, ensure_ascii=True) + "\n")
        temp.replace(path)
    finally:
        temp.unlink(missing_ok=True)


def record(args):
    path = confined(args.log, "build/000")
    require(path.suffix == ".jsonl", "Use a local .jsonl log under build/000")
    require(args.evidence.strip(), "Provide a CI run or other reviewable reference")
    start, end = (datetime.fromisoformat(value) for value in (args.started, args.ready))
    require(start.tzinfo and end.tzinfo and start <= end <= datetime.now(timezone.utc),
            "Supply timezone-qualified start and proof times for a completed task")
    row = dict(task_id=args.task_id.strip(), kind=args.kind.strip(), started=start.isoformat(),
               ready=end.isoformat(), minutes=(end - start).total_seconds() / 60,
               first_pass=args.first_pass == "yes", interventions=args.interventions,
               evidence=args.evidence.strip(), **{k: getattr(args, k) for k in COUNTERS})
    path.parent.mkdir(parents=True, exist_ok=True)
    with writer(path.parent):
        prior = path.read_text(encoding="utf-8") if path.exists() else ""
        rows = [json.loads(s) for s in prior.splitlines() if s.strip()]
        if rows and "ready" in rows[-1]:
            require(datetime.fromisoformat(rows[-1]["ready"]) <= end, "Record tasks in completion order")
        progress = collect([*rows, row])[row["kind"]]
        append(path, prior, row)
    return dict(message=f"Recorded {row['task_id']} in {path}", output=str(path), progress=progress)


def attach(args):
    """Attach a settled local measurement after completion, even when counters arrive late."""
    path = confined(args.log, "build/000")
    require(path.suffix == ".jsonl", "Use a local .jsonl log under build/000")
    profile = json.loads(confined(args.profile, "build/000").read_text(encoding="utf-8-sig"))
    target = profile_log(path)
    with writer(target.parent):
        rows = (json.loads(s) for s in delivery_log(path).read_text(encoding="utf-8").splitlines() if s.strip())
        matches = [row for row in rows if row["task_id"] == args.task_id]
        require(len(matches) == 1, "Expected one completed delivery")
        sample = measure(profile, matches[0])
        prior = target.read_text(encoding="utf-8") if target.exists() else ""
        for line in prior.splitlines():
            old = json.loads(line)
            if old["task_id"] == args.task_id:
                require(old == profile, "Conflicting task profile")
                return dict(message="Profile already recorded", sample=sample)
        append(target, prior, profile)
    return dict(message=f"Recorded local measurements in {target}", sample=sample)


def api(endpoint):
    return json.loads(subprocess.check_output(
        ["gh", "api", "--hostname", "github.com", f"repos/retroSoC/blit/{endpoint}"], timeout=45))


def milestone(run, pr):
    require(run["event"] == "pull_request" and run["path"] == ".github/workflows/build.yml"
            and run["head_branch"] == pr["head"]["ref"] and run["status"] == "completed",
            "Expected completed Blit CI for this PR branch")
    return dict(run=run["id"], attempt=run["run_attempt"], head=run["head_sha"],
                created=run["created_at"], completed=run["updated_at"], conclusion=run["conclusion"])


def confirmed_completion(first, current, pr):
    """An attempt's updated_at can lag its run. Require independent completion evidence."""
    require(first["conclusion"] == "success" and first["head"] == pr["head"]["sha"]
            and dict(first, completed=current["completed"]) == current
            and instant(current["completed"]) < instant(first["completed"]),
            "Conflicting CI run or attempt")
    data = api(f"actions/runs/{first['run']}/attempts/{first['attempt']}/jobs")
    jobs = data["jobs"]
    require(data["total_count"] == len(jobs) == 2
            and {job["name"] for job in jobs} == {"blit/equivalence", "blit/verify"}
            and all(job["run_id"] == first["run"] and job["run_attempt"] == first["attempt"]
                    and job["head_sha"] == first["head"] and job["status"] == "completed"
                    and job["conclusion"] == "success" and job["completed_at"]
                    and instant(job["completed_at"]) >= instant(first["created"]) for job in jobs)
            and max(instant(job["completed_at"]) for job in jobs) == instant(current["completed"]),
            "Job completion does not confirm the workflow time")
    return current


def delivery(args):
    if args.complete is not None:
        require(all((args.accepted, args.finished, args.pages, args.category, args.verification,
                     args.cleanup)), "Provide accepted, finished, pages, category, verification and cleanup")
    path = confined(args.log, "build/000")
    require(path.suffix == ".jsonl", "Use a local .jsonl log under build/000")
    tasks = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    matches = [t for t in tasks if t.get("task_id") == args.task_id]
    require(len(matches) == 1, "Provide one recorded task ID")
    task = matches[0]
    number = args.audit if args.audit is not None else args.complete
    require(number > 0, "Use a positive PR number")
    pr = api(f"pulls/{number}")
    require(pr["base"]["ref"] == "main" and pr["number"] == number
            and pr["head"]["repo"]["full_name"] == "retroSoC/blit", "Unexpected PR")
    require(instant(task["ready"]) >= instant(pr["created_at"]), "Ready time precedes PR creation")
    match = re.fullmatch(r"https://github.com/retroSoC/blit/actions/runs/([0-9]+)(?:/attempts/([0-9]+))?",
                         task["evidence"])
    require(match, "Provide the first Blit CI run URL as evidence")
    run, attempt = match[1], match[2] or "1"
    first = milestone(api(f"actions/runs/{run}/attempts/{attempt}"), pr)
    require(first["run"] == int(run) and first["attempt"] == int(attempt)
            and instant(pr["created_at"]) <= instant(first["created"]) <= instant(first["completed"]),
            "First CI timestamps or identity do not match")
    require(first["conclusion"] in ("success", "failure", "timed_out")
            and (first["conclusion"] == "success") == task["first_pass"], "First CI outcome mismatch")
    if instant(first["completed"]) > instant(task["ready"]) and first["conclusion"] == "success":
        first = confirmed_completion(first, milestone(api(f"actions/runs/{run}"), pr), pr)
    require(instant(first["completed"]) <= instant(task["ready"]), "First CI result after observation")
    if args.audit:
        return dict(message=f"Verified first CI evidence for {args.task_id}", first=first)
    require(pr["merged_at"], "Wait for merge before completing a delivery")
    head = pr["head"]["sha"]
    require(re.fullmatch("[0-9a-f]{40}", head), "Missing PR head")
    runs = api(f"actions/workflows/build.yml/runs?event=pull_request&head_sha={head}&per_page=1")
    final = milestone(runs["workflow_runs"][0], pr)
    if (first["run"], first["attempt"]) == (final["run"], final["attempt"]) and (
            instant(first["completed"]) > instant(final["completed"])):
        first = confirmed_completion(first, final, pr)
    require(instant(args.finished) <= datetime.now(timezone.utc), "Completion is in the future")
    require(re.fullmatch("[a-z][a-z0-9-]*", args.category), "Use a short lowercase category")
    entry = dict(schema_version=1, task_id=args.task_id, category=args.category, pages=args.pages,
                 pr=number, head=head, accepted=args.accepted, opened=pr["created_at"],
                 first=first, final=final, merged=pr["merged_at"], finished=args.finished,
                 verification=args.verification, cleanup=args.cleanup,
                 usage={k: getattr(args, k) for k in USAGE if getattr(args, k) is not None})
    sample = delivery_sample(task, entry)
    extra = delivery_log(path)
    with writer(extra.parent):
        prior = extra.read_text(encoding="utf-8") if extra.exists() else ""
        for line in prior.splitlines():
            old = json.loads(line)
            if old["task_id"] == args.task_id:
                require(old == entry, "Conflicting delivery for this task")
                return dict(message="Delivery already recorded", sample=sample)
        append(extra, prior, entry)
    return dict(message=f"Recorded delivery in {extra}", sample=sample)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--log", type=Path, default=Path("build/000/tasks.jsonl"))
    p.add_argument("--task-id", required=True)
    action = p.add_mutually_exclusive_group(required=True)
    action.add_argument("--first-pass", choices=("yes", "no"), help="Record a prepared patch as before")
    action.add_argument("--audit", type=int, metavar="PR", help="Check first CI evidence without writes")
    action.add_argument("--complete", type=int, metavar="PR", help="Join a merged PR to the recorded task")
    action.add_argument("--profile", type=Path, help="Attach a local measurement file to a completed delivery")
    for field in ("kind", "started", "ready", "evidence"):
        p.add_argument("--" + field)
    p.add_argument("--interventions", type=int)
    done = p.add_argument_group("Delivery details for --complete", "Use observed ISO 8601 times with offsets. "
                                "Omit unknown usage. Input tokens include cached input.")
    for field in ("accepted", "finished", "category"):
        done.add_argument("--" + field)
    done.add_argument("--pages", type=int)
    done.add_argument("--verification", choices=("passed", "failed"))
    done.add_argument("--cleanup", choices=("removed", "retained"))
    for field in USAGE:
        done.add_argument("--" + field.replace("_", "-"), type=int)
    for counter in COUNTERS:
        p.add_argument("--" + counter.replace("_", "-"), type=int, default=0)

    def run(args):
        details = ("accepted", "finished", "category", "pages", "verification", "cleanup", *USAGE)
        if args.complete is None and any(getattr(args, field) is not None for field in details):
            p.error("Delivery details require --complete")
        if args.first_pass is None:
            if any((args.kind, args.started, args.ready, args.evidence, args.interventions is not None,
                    *(getattr(args, field) for field in COUNTERS))):
                p.error("Use --first-pass to record the initial observation separately")
            return attach(args) if args.profile else delivery(args)
        if not all((args.kind, args.started, args.ready, args.evidence)) or args.interventions is None:
            p.error("Provide kind, started, ready, evidence and interventions")
        return record(args)

    cli(p, run)
