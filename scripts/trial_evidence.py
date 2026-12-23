# SPDX-License-Identifier: MIT
"""Observe one supervised JSONL trial. Resume collects evidence only, never a second answer."""
import argparse
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time
from uuid import uuid4

from common import ROOT, cli, confined, digest, parser, read_json
from publish import writer
from skill_trial import CASES, prompts
from structure import require
from trial_snapshot import snapshot


def save(path, value):
    """Publish one complete checkpoint. Readers never consume a partial JSON file."""
    temporary = path.with_name(f".{uuid4().hex}.tmp")
    try:
        with temporary.open("x", encoding="utf-8", newline="\n") as handle:
            if not isinstance(value, str):
                value = json.dumps(value, ensure_ascii=True, sort_keys=True) + "\n"
            handle.write(value)
            handle.flush()
            os.fsync(handle.fileno())
        temporary.replace(path)
    finally:
        temporary.unlink(missing_ok=True)


def sandbox_snapshot(root):
    """Use the offline Windows identity for files it owns, without changing ACLs."""
    sandbox = shutil.which("codex.exe")
    require(sandbox, "Windows recovery requires the native codex.exe sandbox command")
    args = [sandbox, "sandbox", "-C", str(root), "-P", ":read-only", "--include-managed-config",
            "-c", 'windows.sandbox="elevated"', "--", sys.executable, "-I", "-B", "-S",
            str(ROOT / "scripts/trial_snapshot.py")]
    output = subprocess.check_output(args, stderr=subprocess.PIPE, timeout=120)
    result = json.loads(output)
    require(isinstance(result, dict) and set(result) == {"head", "refs", "remote", "status", "index", "files"}
            and isinstance(result["files"], dict), "Invalid sandbox snapshot")
    return result


def capture(root):
    failures = []
    for attempt in range(3):
        try:
            return dict(snapshot(root), reader="host", retries=failures)
        except (PermissionError, FileNotFoundError) as exc:
            failures.append(type(exc).__name__)
            if attempt < 2:
                time.sleep(0.15 * (attempt + 1))
            elif sys.platform != "win32":
                raise
    return dict(sandbox_snapshot(root), reader="windows-read-only", retries=failures)


def observe(root, session, meta, command):
    """Run exactly one caller-selected client. Do not infer its exit from the events."""
    before = capture(root)
    require(before["head"] == meta["fixture_head"] and not before["remote"]
            and before["status"] == meta["initial_status"], "Fixture changed before evaluation")
    save(session / "before.json", before)
    inputs = digest(root.parent / "input.json")
    initial = digest(session / "before.json")
    poppler_excluded = shutil.which("pdftoppm") is None
    start = datetime.now(timezone.utc)
    clock = time.monotonic()
    process = subprocess.run(command, input=meta["prompt"].encode("utf-8"), cwd=root,
                             stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)
    # Commit the native return code before decoding output or touching the checkout.
    run = dict(case=meta["case"], exit=process.returncode, start=start.isoformat(),
               end=datetime.now(timezone.utc).isoformat(), seconds=round(time.monotonic() - clock, 3),
               input_sha256=inputs, before_sha256=initial, popplerExcluded=poppler_excluded)
    save(session / "run.json", run)
    events = []
    for number, line in enumerate(process.stdout.splitlines(), 1):
        if not line.strip():
            continue
        try:
            event = json.loads(line)
            kind = event["type"]
            if not isinstance(kind, str) or (kind == "item.completed" and
                    not isinstance(event["item"]["type"], str)):
                raise ValueError("Malformed client event")
        except (ValueError, KeyError, TypeError):
            # Never retain an unrecognized line that might contain private diagnostics.
            event = {"type": "invalid_event", "line": number}
            kind = "invalid_event"
        if kind in {"thread.started", "turn.completed", "turn.failed", "error", "invalid_event"} or (
                kind == "item.completed" and event["item"]["type"] != "reasoning"):
            events.append(json.dumps(event, ensure_ascii=True) + "\n")
    save(session / "events.jsonl", "".join(events))
    save(session / "evidence.json", dict(
        case=run["case"], client_exit=run["exit"], postflight="pending", ready_for_review=False,
        hashes={name: digest(session / name) for name in ("run.json", "events.jsonl", "before.json")}))


def command_result(item):
    """A shell may exit zero after a verifier already returned a nonzero result."""
    reported = []
    for line in item.get("aggregated_output", "").splitlines():
        if not line.lstrip().startswith("{"):
            continue
        try:
            data = json.loads(line)
        except ValueError:
            continue
        if isinstance(data, dict) and type(data.get("exit_code")) is int:
            reported.append(data["exit_code"])
    return dict(id=item.get("id"), exit=item.get("exit_code"), reported_exits=reported)


def finish(root, session):
    evidence = read_json(session / "evidence.json")
    expected = {"run.json", "events.jsonl", "before.json"}
    if evidence["postflight"] == "complete":
        expected.add("after.json")
    require(set(evidence["hashes"]) == expected, "Missing evidence digest")
    for name in expected:
        require(digest(confined(session / name, session)) == evidence["hashes"][name],
                f"Evidence changed: {name}")
    run = read_json(session / "run.json")
    require(type(run["exit"]) is int and run["exit"] == evidence["client_exit"],
            "Missing or conflicting client exit")
    require(run["input_sha256"] == digest(root.parent / "input.json")
            and run["before_sha256"] == digest(session / "before.json"), "Trial identity changed")
    if evidence["postflight"] == "complete":
        return evidence
    require(evidence["postflight"] == "pending", "Unknown postflight state")
    trace = session / "events.jsonl"
    events = [json.loads(line) for line in trace.read_text(encoding="utf-8").splitlines()]
    threads = [e["thread_id"] for e in events if e["type"] == "thread.started"]
    items = [e["item"] for e in events if e["type"] == "item.completed"]
    messages = [i["text"] for i in items if i["type"] == "agent_message"]
    commands = [command_result(i) for i in items if i["type"] == "command_execution"]
    completed = (len(threads) == 1 and bool(threads[0]) and bool(messages) and bool(messages[-1].strip())
                 and events[-1]["type"] == "turn.completed"
                 and sum(e["type"] in {"turn.completed", "turn.failed"} for e in events) == 1)
    ready = (run["exit"] == 0 and completed and not any(e["type"] == "invalid_event" for e in events)
             and all(type(i["exit"]) is int for i in commands))
    evidence.update(turn_completed=completed, thread=threads[0] if len(threads) == 1 else None,
                    commands=commands)
    save(session / "evidence.json", evidence)
    try:
        after = capture(root)
        save(session / "after.json", after)
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        evidence.setdefault("collection_errors", []).append(type(error).__name__)
        save(session / "evidence.json", evidence)
        raise
    evidence["hashes"]["after.json"] = digest(session / "after.json")
    evidence.update(postflight="complete", collected_at=datetime.now(timezone.utc).isoformat(),
                    reader=after["reader"], retries=after["retries"],
                    ready_for_review=ready, exit_code=0 if ready else 1,
                    message="Evidence ready for review" if ready else "Client or trace incomplete")
    save(session / "evidence.json", evidence)
    return evidence


def collect(args):
    require(re.fullmatch(r"[a-zA-Z0-9_-]+", args.run) and 1 <= args.case <= 20, "Invalid run or case")
    case = confined(Path("build/000/trials") / args.run / f"{args.case:02}", "build/000/trials")
    root = confined(case / "repo", case).absolute()
    session = confined(case / "session", case)
    require(root.is_dir(), "Prepare a new trial first")
    meta = read_json(confined(case / "input.json", case))
    require(meta["case"] == args.case and meta["rubric"] == digest(CASES)
            and meta["prompt"] == prompts()[args.case - 1], "Wrong case or scoring key")
    command = args.command
    if args.resume:
        require(not command and session.is_dir(), "Resume requires a saved session and no command")
    else:
        require(not os.getenv("CI") and not os.getenv("GITHUB_ACTIONS"), "Supervised local trials only")
        require(command[:1] == ["--"] and len(command) > 1 and Path(command[1]).is_absolute(),
                "Provide -- followed by an absolute isolated client executable and its arguments")
        require(not Path(command[1]).resolve().is_relative_to(case.absolute()), "Use a trusted external client")
        session.mkdir(exist_ok=False)
    with writer(session):
        if not args.resume:
            observe(root, session, meta, command[1:])
        return finish(root, session)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--run", required=True)
    p.add_argument("--case", type=int, required=True)
    p.add_argument("--resume", action="store_true", help="Retry an interrupted postflight without a client")
    p.add_argument("command", nargs=argparse.REMAINDER, help="-- /path/to/client [arguments], prompt on stdin")
    cli(p, collect)
