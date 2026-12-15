# SPDX-License-Identifier: MIT
"""Append one completed, comparable observation to an ignored local task log."""
from datetime import datetime, timezone
import json
from pathlib import Path
from uuid import uuid4

from common import cli, confined, parser
from metrics import collect, COUNTERS
from publish import writer
from structure import require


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
    return dict(message=f"Recorded {row['task_id']} in {path}", output=str(path), progress=progress)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--log", type=Path, default=Path("build/000/tasks.jsonl"))
    for field in ("task-id", "kind", "started", "ready", "evidence"):
        p.add_argument("--" + field, required=True)
    p.add_argument("--first-pass", choices=("yes", "no"), required=True)
    p.add_argument("--interventions", type=int, required=True)
    for counter in COUNTERS:
        p.add_argument("--" + counter.replace("_", "-"), type=int, default=0)
    cli(p, record)
