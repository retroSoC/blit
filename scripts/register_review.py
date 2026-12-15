# SPDX-License-Identifier: MIT
"""Trusted reviewer host only. An agent can produce evidence but has no Git credentials."""
import json
import os
import subprocess
from pathlib import Path

from common import cli, parser, read_json
from controlled_merge import evaluate, gh
from merge_policy import REPO, grant, need


def register(args):
    raw = os.environ.get("BLIT_GRANT", "")
    current = evaluate(args.pr, raw, reviewing=True)["evidence"]
    if not args.submit:
        return dict(message=json.dumps(current), expected=current, submitted=False)
    need(args.record, "Supply an independently reviewed record")
    decision = read_json(args.record)
    need(decision == current, "Review must match the current head, base, run and exact comparison")
    reviewer = json.loads(gh("api", "user"))["id"]
    auth = grant(raw)
    need(reviewer in auth["reviewers"] and reviewer not in auth["authors"],
         "Independent reviewer identity required")
    payload = dict(commit_id=current["head"], event="APPROVE", body=json.dumps(decision))
    response = subprocess.run(["gh", "api", "-X", "POST", f"repos/{REPO}/pulls/{args.pr}/reviews",
                               "--input", "-"], input=json.dumps(payload), capture_output=True,
                              text=True, check=True, timeout=30)
    record = json.loads(response.stdout)
    need(record["commit_id"] == current["head"] and record["state"] == "APPROVED",
         "Inspect the review before any retry")
    return dict(message=record["html_url"], review=record["id"], submitted=True)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--pr", required=True, type=int)
    p.add_argument("--record", type=Path)
    p.add_argument("--submit", action="store_true", help="Requires explicit review-host authorization")
    cli(p, register)
