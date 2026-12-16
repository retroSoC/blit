# SPDX-License-Identifier: MIT
"""Trusted control plane. Query metadata only. Never fetch a candidate checkout here."""
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess

from common import cli, git, parser
from merge_policy import BASE, CONTROL, REPO, Denied, candidate, grant, need
from merge_policy import paths, protection, receipt, review

APP = 15368  # github.com/apps/github-actions


def gh(*args):
    result = subprocess.run(["gh", *args], capture_output=True, text=True, timeout=45)
    need(result.returncode == 0, "GitHub request failed. Check permissions and state manually.")
    return result.stdout


def api(endpoint):
    return json.loads(gh("api", f"repos/{REPO}/{endpoint}"))


def items(endpoint):
    pages = json.loads(gh("api", "--paginate", "--slurp", f"repos/{REPO}/{endpoint}"))
    need(isinstance(pages, list) and pages and all(isinstance(page, list) for page in pages),
         "invalid page set")
    return [item for page in pages for item in page]


def complete(obj, key):
    need(obj["total_count"] == len(obj[key]), "incomplete GitHub response")
    return obj[key]


def evaluate(number, raw, *, reviewing=False):
    auth = grant(raw)
    main = git("rev-parse", "HEAD")
    need(git("status", "--porcelain") == "", "trusted checkout must be clean")
    branch = api("branches/main")
    need(branch["protected"] is True and branch["commit"]["sha"] == main, "unprotected or stale main")
    protection(api("rules/branches/main"), APP)
    pr = api(f"pulls/{number}")
    need(pr["number"] == number, "wrong PR")
    candidate(pr, auth, main)
    head = pr["head"]["sha"]
    commits = items(f"pulls/{number}/commits?per_page=100")
    need(commits and len(commits) == pr["commits"] and commits[-1]["sha"] == head and all(
        (c[k] or {}).get("id") in auth["authors"] for c in commits for k in ("author", "committer")),
        "unrecognized commit identity or incomplete history")
    changes = items(f"pulls/{number}/files?per_page=100")
    level = paths(pr, changes, api(f"git/trees/{head}?recursive=1"))
    need(level in auth["levels"], "level is not authorized")

    workflow = api("actions/workflows/build.yml")
    runs = complete(api(f"actions/workflows/build.yml/runs?event=pull_request&head_sha={head}&per_page=100"),
                    "workflow_runs")
    need(runs, "no CI runs")
    run = max(runs, key=lambda r: r["id"])
    need(all((run.get(k) or {}).get("id") in auth["authors"] for k in ("actor", "triggering_actor")),
         "CI actor outside scope")
    run_id, attempt = int(run["id"]), int(run["run_attempt"])
    root = f"actions/runs/{run_id}"
    jobs = complete(api(f"{root}/attempts/{attempt}/jobs?per_page=100"), "jobs")
    artifacts = complete(api(f"{root}/artifacts?per_page=100"), "artifacts")
    evidence = receipt(pr, run, workflow, jobs, artifacts)
    for job in jobs:
        ref = job["check_run_url"].split("/")[-1]
        need(ref.isdigit(), "missing check identity")
        check = api(f"check-runs/{ref}")
        need(check["app"]["id"] == APP and check["name"] == job["name"]
             and check["head_sha"] == head and check["conclusion"] == "success",
             "unknown check provider or state")
    if reviewing:
        need(level == "L2", "only L2 candidates require this receipt")
    else:
        review(level, evidence, items(f"pulls/{number}/reviews?per_page=100"), auth)
    return dict(evidence=evidence, level=level, grant_id=auth["id"],
                grant_hash=hashlib.sha256(raw.encode()).hexdigest())


def write_candidate(number, raw):
    # Evidence collection stays available while L2 delivery remains manual.
    result = evaluate(number, raw)
    need(result["level"] == "L1", "L2 requires manual delivery")
    return result


def fingerprint(obj):
    return hashlib.sha256(json.dumps(obj, sort_keys=True).encode()).hexdigest()


def merge(number, expected):
    raw = os.environ.get("BLIT_GRANT", "")
    need(os.environ.get("BLIT_WRITE") == "true", "writes disabled")
    need(os.environ.get("GITHUB_ACTIONS") == "true" and os.environ.get("GITHUB_REF") == "refs/heads/main"
         and os.environ.get("GITHUB_REPOSITORY") == REPO
         and os.environ.get("GITHUB_EVENT_NAME") in {"schedule", "workflow_dispatch"}
         and os.environ.get("GITHUB_WORKFLOW_REF") == f"{REPO}/{CONTROL}@refs/heads/main",
         "not a trusted main run")
    decision = write_candidate(number, raw)
    need(fingerprint(decision) == expected, "decision changed since read-only preflight")
    proof = decision["evidence"]
    need(api("actions/workflows/controlled-merge.yml")["state"] == "active", "kill switch active")
    current = api(f"pulls/{number}")
    candidate(current, grant(raw), proof["base"])
    need(current["head"]["sha"] == proof["head"] and current["merge_commit_sha"] == proof["tested"]
         and api("branches/main")["commit"]["sha"] == proof["base"], "PR or base moved")
    grant(raw)  # Check expiry at the write boundary.
    gh("pr", "merge", str(number), "--repo", REPO, "--squash", "--match-head-commit", proof["head"])
    final = api(f"pulls/{number}")
    need(final["merged"] is True and final["head"]["sha"] == proof["head"], "verify merge manually")
    sha = final["merge_commit_sha"]
    need(re.fullmatch("[0-9a-f]{40}", sha), "missing final revision")
    return sha


def output(name, value):
    if os.environ.get("GITHUB_OUTPUT"):
        with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as f:
            print(f"{name}={value}", file=f)


def main(args):
    if args.apply is not None:
        sha = merge(args.apply, args.decision)
        output("merged", sha)
        return dict(message=f"Merged PR {args.apply} at {sha}", merged=sha)
    raw = os.environ.get("BLIT_GRANT", "")
    if not raw:
        return dict(message="Report only. No authorization configured.", decisions=[])
    grant(raw)
    decisions = []
    for entry in items(f"pulls?base={BASE}&state=open&per_page=100"):
        number = int(entry["number"])
        try:
            result = write_candidate(number, raw)
        except Denied as error:
            decisions.append(dict(pr=number, manual=str(error)))
            continue
        except (ValueError, KeyError, IndexError, TypeError, AttributeError):
            decisions.append(dict(pr=number, manual="malformed or incomplete metadata"))
            continue
        decisions.append(result)
        # Only one write per run. Later candidates need the new main as their base.
        output("number", number)
        output("decision", fingerprint(result))
        break
    return dict(message=json.dumps(decisions), decisions=decisions)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--apply", type=int, help="Trusted scheduled workflow only")
    p.add_argument("--decision", help="Read-only preflight fingerprint")
    cli(p, main)
