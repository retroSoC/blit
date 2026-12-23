# SPDX-License-Identifier: MIT
"""Manage Blit hooks and merged branches. Set BLIT_TASK_BRANCH for task-scoped Git operations."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

REPO = "retroSoC/blit"
TITLE = re.compile(r"(feat|fix|chore|docs|refactor|test|ci|build|perf|style|revert)"
                   r"(\([a-z0-9._/-]+\))?!?: \S[^\r\n]*")
QUERY = """query {
  repository(owner:"retroSoC", name:"blit") {
    defaultBranchRef { name target { oid } }
    active: pullRequests(states:[OPEN], first:100) {
      pageInfo { hasNextPage }
      nodes { baseRefName headRefName }
    }
    merged: pullRequests(states:[MERGED], baseRefName:"main", first:100,
                         orderBy:{field:UPDATED_AT, direction:DESC}) {
      nodes { number headRepository { nameWithOwner } headRefName headRefOid
              headRef { target { oid } } mergeCommit { oid } }
    }
  }
}"""
MARKER = "# Managed by Blit git_policy.py"
HOOKS = {
    "commit-msg": 'check "$1"',
    "post-checkout": "cleanup",
    "reference-transaction": "cleanup",
}


def git(*args, data=None):
    # update-ref --stdin needs LF even when the hook runs on Windows.
    raw = subprocess.check_output(["git", *args], input=data.encode("utf-8") if data else None)
    return raw.decode("utf-8").rstrip("\r\n")


def check_title(title):
    if not TITLE.fullmatch(title):
        raise ValueError("Use a typed subject, e.g. feat: add previews, fix: align labels or chore: update tools")


def check_pr(event):
    pr = event["pull_request"]
    check_title(pr["title"])
    base, head = pr["base"]["sha"], pr["head"]["sha"]
    if not all(re.fullmatch("[0-9a-f]{40}", value) for value in (base, head)):
        raise ValueError("Missing PR revisions")
    subjects = git("log", "--no-merges", "--format=%s", f"{base}..{head}", "--")
    for subject in subjects.splitlines():
        check_title(subject)


def local_heads():
    occupied = set()
    for field in git("worktree", "list", "--porcelain", "-z").split("\0"):
        if field == "detached":
            # A detached worktree may have a rebase or bisect in progress.
            return {}
        if field.startswith("branch "):
            occupied.add(field[7:])
    result = {}
    for row in git("for-each-ref", "--format=%(refname)%09%(objectname)%09%(upstream)",
                   "refs/heads/dev/").splitlines():
        ref, sha, upstream = row.split("\t")
        name = ref.removeprefix("refs/heads/")
        if ref not in occupied and upstream == f"refs/remotes/origin/{name}":
            result[name] = sha
    return result


def eligible(repo, heads):
    if repo["defaultBranchRef"]["name"] != "main" or repo["active"]["pageInfo"]["hasNextPage"]:
        return {}
    busy = {p[k] for p in repo["active"]["nodes"] for k in ("baseRefName", "headRefName")}
    found = {}
    for pr in repo["merged"]["nodes"]:
        name = pr["headRefName"]
        if (name.startswith("dev/") and name not in busy and name in heads
                and (pr["headRepository"] or {}).get("nameWithOwner") == REPO
                and pr["headRef"] is None and heads[name] == pr["headRefOid"]
                and pr["mergeCommit"]):
            found[name] = pr["mergeCommit"]["oid"]
    return found


def repository_state():
    raw = subprocess.check_output(["gh", "api", "--hostname", "github.com", "graphql",
                                   "-f", "query=" + QUERY], timeout=15)
    response = json.loads(raw)
    if response.get("errors"):
        raise ValueError("Incomplete GitHub response")
    return response["data"]["repository"]


def cleanup(apply, branch=None, head=None):
    # Squashes have new commit IDs. Require an exact merged PR head and an
    # integrated squash commit, even if a local remote-tracking ref is gone.
    scope = os.environ.get("BLIT_TASK_BRANCH")
    if scope is not None and (not scope or scope != branch):
        raise ValueError("Use --branch matching BLIT_TASK_BRANCH and its verified --head")
    if branch is not None or head is not None:
        if not (branch and branch.startswith("dev/") and re.fullmatch("[0-9a-f]{40}", head or "")):
            raise ValueError("Provide both --branch dev/<task> and --head <full PR commit SHA>")
        git("check-ref-format", "refs/heads/" + branch)

    def skipped(reason):
        if branch:
            print(f"No cleanup for {branch}: {reason}")

    heads = local_heads()
    if branch:
        if heads.get(branch) != head:
            return skipped("absent, busy, changed or missing matching upstream")
        heads = {branch: head}
    if not heads:
        return
    if git("remote", "get-url", "origin").removesuffix(".git") not in (
            f"git@github.com:{REPO}", f"https://github.com/{REPO}", f"ssh://git@github.com/{REPO}"):
        return skipped("unexpected origin")
    repo = repository_state()
    main = repo["defaultBranchRef"]["target"]["oid"]
    if main != git("rev-parse", "refs/remotes/origin/main"):
        return skipped("stale origin/main")
    if branch and main != git("rev-parse", "refs/heads/main"):
        return skipped("local main has not been synchronized")
    candidates = eligible(repo, heads)
    if not candidates:
        return skipped("missing merge evidence, incomplete results or active dependency")
    latest = local_heads()
    for name, merge in candidates.items():
        sha = heads[name]
        if latest.get(name) != sha or subprocess.run(
                ["git", "merge-base", "--is-ancestor", merge, main]).returncode:
            skipped("branch changed or squash not reachable from main")
            continue
        if not apply:
            print(f"Eligible: {name} {sha}")
            continue
        if local_heads().get(name) != sha:
            skipped("branch changed or became busy")
            continue
        # Compare-and-delete refuses to discard a concurrent new commit.
        tracking = "refs/remotes/origin/" + name
        old = git("for-each-ref", "--format=%(objectname)", tracking)
        if old and old != sha:
            skipped("remote-tracking branch changed")
            continue
        updates = f"delete refs/heads/{name} {sha}\n"
        if old:
            updates += f"delete {tracking} {sha}\n"
        git("update-ref", "--no-deref", "--stdin", data=updates)
        git("config", "--local", "--remove-section", "branch." + name)
        if subprocess.run(["git", "config", "--local", "--get", "branch.main.vscode-merge-base"],
                          capture_output=True, text=True).stdout.strip() == "origin/" + name:
            git("config", "--local", "branch.main.vscode-merge-base", "origin/main")
        print(f"Removed merged branch {name} at {sha[:12]}")


def install(*, check=False):
    if subprocess.run(["git", "config", "--get", "core.hooksPath"],
                      stdout=subprocess.DEVNULL).returncode != 1:
        raise ValueError("Existing core.hooksPath configured. Preserve the custom hooks.")
    directory = Path(git("rev-parse", "--git-common-dir")) / "hooks"
    # Copy reviewed code into Git's private directory. Never execute a hook
    # straight from a branch that has just been checked out.
    target = directory / "blit-policy.py"
    for p in [target, *(directory / name for name in HOOKS)]:
        if p.is_symlink() or (p.exists() and MARKER not in p.read_text(encoding="utf-8").splitlines()[:2]):
            raise ValueError(f"Refusing to replace an unrelated hook: {p}")
    files = {target: MARKER + "\n" + Path(__file__).read_text(encoding="utf-8")}
    for name, command in HOOKS.items():
        lines = ["#!/bin/sh", MARKER]
        if name == "reference-transaction":
            lines += ['[ "$1" = committed ] || exit 0',
                      "grep -Eq ' refs/(heads|remotes/origin)/main$' || exit 0"]
        if name == "post-checkout":
            lines += ['[ "$3" = 1 ] && [ "$(git symbolic-ref -q HEAD)" = refs/heads/main ] || exit 0']
        if name != "commit-msg":
            lines += ['[ -n "$(git for-each-ref --count=1 --format="%(refname)" refs/heads/dev/)" ] || exit 0']
            # During delivery the explicit cleanup runs only after post-merge verification.
            lines += ['if [ "${BLIT_TASK_BRANCH+x}" = x ]; then',
                      '  echo "Blit: deferred cleanup for task delivery" >&2', '  exit 0', 'fi']
        lines += ["py=python", "command -v python >/dev/null 2>&1 || py=python3",
                  '"$py" -I "$(dirname "$0")/blit-policy.py" ' + command]
        if name != "commit-msg":
            lines += ["exit 0"]
        files[directory / name] = "\n".join(lines) + "\n"
    if check:
        for path, expected in files.items():
            if not path.is_file() or path.read_text(encoding="utf-8") != expected:
                raise ValueError(f"Missing or stale {path.name}. Review and reinstall the managed hooks.")
        print("Blit hook snapshot matches the current policy")
        return
    directory.mkdir(exist_ok=True)
    for path, content in files.items():
        path.write_text(content, encoding="utf-8", newline="\n")
        if path != target:
            path.chmod(0o755)
    if "origin" in git("remote").splitlines():
        git("config", "--local", "remote.origin.prune", "true")
    print(f"Installed Blit hooks in {directory}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("install")
    commands.add_parser("check-hooks", help="Check the installed snapshot without changing it")
    commands.add_parser("check").add_argument("file", type=Path)
    commands.add_parser("check-pr").add_argument("event", type=Path)
    for name in ("list", "cleanup"):
        command = commands.add_parser(name)
        command.add_argument("--branch", help="Restrict to this task's dev/ branch")
        command.add_argument("--head", help="Full verified PR head SHA, required with --branch")
    args = parser.parse_args()
    try:
        if args.command in ("install", "check-hooks"):
            install(check=args.command == "check-hooks")
        elif args.command == "check-pr":
            check_pr(json.loads(args.event.read_text(encoding="utf-8")))
        elif args.command == "check":
            check_title(args.file.read_text(encoding="utf-8-sig").partition("\n")[0])
        else:
            cleanup(args.command == "cleanup", args.branch, args.head)
    except (KeyError, TypeError, ValueError, OSError, subprocess.SubprocessError) as exc:
        sys.exit(f"Blit {args.command}: {exc}")
