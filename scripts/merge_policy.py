# SPDX-License-Identifier: MIT
"""Pure decisions for the trusted main workflow. Unknown inputs never grant access."""
from datetime import datetime, timezone
import json
from pathlib import PurePosixPath
import re

REPO = "retroSoC/blit"
BASE = "main"
CI = ".github/workflows/build.yml"
CONTROL = ".github/workflows/controlled-merge.yml"
CHECK = "blit/verify"
DOCS = {"README.md", "assets/README.md", "fonts/README.md"}
LAYOUT = {"templates/theme.typ", "templates/components.typ"}


class Denied(ValueError):
    pass


def need(condition, message):
    if not condition:
        raise Denied(message)


def grant(raw, now=None):
    need(bool(raw), "authorization absent")
    data = json.loads(raw)
    need(data["repository"] == REPO and data["enabled"] is True, "authorization disabled")
    need(re.fullmatch(r"[A-Za-z0-9_.-]{1,64}", data["id"]), "invalid grant ID")
    times = [datetime.fromisoformat(data[k]) for k in ("starts", "expires")]
    now = now or datetime.now(timezone.utc)
    need(all(t.tzinfo is not None for t in times) and times[0] <= now < times[1],
         "outside authorization window")
    for key in ("authors", "reviewers"):
        need(isinstance(data[key], list) and all(type(n) is int and n > 0 for n in data[key]),
             "invalid actor IDs")
    need(data["authors"] and isinstance(data["levels"], list)
         and set(data["levels"]) <= {"L1", "L2"}, "invalid scope")
    return data


def classify(changed):
    level = "L1"
    need(changed, "no changes")
    for name in changed:
        if name in LAYOUT:
            level = "L2"
        elif name not in DOCS:
            p = PurePosixPath(name)
            need(p.parent.as_posix() == "tests/fixtures/data" and
                 re.fullmatch(r"[a-z0-9_-]+\.(csv|txt|json)", p.name),
                 "manual decision for non-allowlisted path")
    return level


def protection(rules, app):
    need(not any(r["type"] == "merge_queue" for r in rules), "delayed merge not permitted")
    need(any(r["type"] == "pull_request"
             and r["parameters"]["required_review_thread_resolution"] is True for r in rules),
         "require PRs and resolved conversations")
    checks = [r["parameters"] for r in rules if r["type"] == "required_status_checks"]
    need(any(p["strict_required_status_checks_policy"] is True and
             any(c["context"] == CHECK and c.get("integration_id") == app
                 for c in p["required_status_checks"]) for p in checks),
         "strict checks bound to the Actions app are missing")
    need(all(c["context"] == CHECK and c.get("integration_id") == app for p in checks for c in p["required_status_checks"]),
         "unrecognized required checks")


def candidate(pr, authorization, main):
    need(pr["state"] == "open" and pr["draft"] is False and pr["merged"] is False,
         "not an open ready PR")
    need(pr["base"]["ref"] == BASE and pr["base"]["sha"] == main, "base moved")
    need(all(pr[k]["repo"]["full_name"] == REPO for k in ("head", "base")), "foreign branch")
    need(pr["user"]["id"] in authorization["authors"], "author outside scope")
    need(pr["mergeable"] is True and pr["mergeable_state"] == "clean", "merge blocked or unknown")
    for sha in (main, pr["head"]["sha"], pr["merge_commit_sha"]):
        need(re.fullmatch("[0-9a-f]{40}", sha), "invalid revision")


def paths(pr, changes, tree):
    need(len(changes) == pr["changed_files"] <= 3000, "incomplete changes")
    need(len({f["filename"] for f in changes}) == len(changes), "duplicate path")
    need(tree["truncated"] is False, "incomplete Git tree")
    by_name = {item["path"]: item for item in tree["tree"]}
    for f in changes:
        need(f["status"] in ("added", "modified"), "unsupported file status")
        obj = by_name.get(f["filename"])
        need(obj and obj["type"] == "blob"
             and obj["mode"] == "100644" and obj["sha"] == f["sha"], "unsafe file type or change")
    return classify([f["filename"] for f in changes])


def receipt(pr, run, workflow, jobs, artifacts):
    need(workflow["path"] == run["path"] == CI and workflow["id"] == run["workflow_id"]
         and workflow["state"] == "active", "unexpected workflow")
    need(run["event"] == "pull_request" and run["head_sha"] == pr["head"]["sha"]
         and run["head_repository"]["full_name"] == REPO
         and run["status"] == "completed" and run["conclusion"] == "success", "invalid CI run")
    need(any(x["number"] == pr["number"] and x["head"]["sha"] == pr["head"]["sha"]
             and x["base"]["sha"] == pr["base"]["sha"] for x in run["pull_requests"]),
         "run has stale PR binding")
    need(sorted(j["name"] for j in jobs) == sorted([CHECK, "blit/equivalence"])
         and all(j["run_id"] == run["id"] and j["run_attempt"] == run["run_attempt"]
                 and j["status"] == "completed" and j["conclusion"] == "success" for j in jobs),
         "required jobs did not succeed in this attempt")
    prefix = f"blit-000-{pr['merge_commit_sha']}-same-"
    suffix = f"-{run['run_attempt']}"
    matches = [a for a in artifacts if a["name"].endswith(suffix)]
    need(len(matches) == 1 and matches[0]["expired"] is False, "missing or ambiguous CI evidence")
    match = re.fullmatch(prefix + "([a-f0-9]{64})" + suffix, matches[0]["name"])
    need(match, "no exact rendering match")
    return dict(repository=REPO, pr=pr["number"], base=pr["base"]["sha"], head=pr["head"]["sha"],
                tested=pr["merge_commit_sha"], run=run["id"], attempt=run["run_attempt"],
                comparison=match[1], verdict="equivalent")


def review(level, evidence, reviews, authorization):
    independent = {}
    for r in sorted(reviews, key=lambda x: x["id"]):
        need(r["state"] in ("APPROVED", "COMMENTED", "DISMISSED"), "outstanding review")
        who = r["user"]["id"]
        if who in authorization["reviewers"] and who not in authorization["authors"]:
            independent[who] = r
    if level == "L2":
        matched = False
        for r in independent.values():
            if r["commit_id"] != evidence["head"] or r["state"] != "APPROVED":
                continue
            # A trusted non-author host submits an exact JSON review, never a PR label.
            try:
                approval = json.loads(r["body"])
            except (TypeError, ValueError) as exc:
                raise Denied("no structured approval") from exc
            need(approval == evidence, "conflicting review receipt")
            matched = True
        need(matched, "independent review required")
