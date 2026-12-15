# SPDX-License-Identifier: MIT
"""Install Blit's local Git hooks or inspect merged development branches."""
import argparse
import json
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


def cleanup(apply):
    # Squashes have new commit IDs. Require an exact merged PR head and an
    # integrated squash commit, even if a local remote-tracking ref is gone.
    heads = local_heads()
    if not heads:
        return
    if git("remote", "get-url", "origin").removesuffix(".git") not in (
            f"git@github.com:{REPO}", f"https://github.com/{REPO}", f"ssh://git@github.com/{REPO}"):
        return
    repo = repository_state()
    main = repo["defaultBranchRef"]["target"]["oid"]
    if main != git("rev-parse", "refs/remotes/origin/main"):
        return
    latest = local_heads()
    for name, merge in eligible(repo, heads).items():
        sha = heads[name]
        if latest.get(name) != sha or subprocess.run(
                ["git", "merge-base", "--is-ancestor", merge, main]).returncode:
            continue
        if not apply:
            print(f"Eligible: {name} {sha}")
            continue
        if local_heads().get(name) != sha:
            continue
        # Compare-and-delete refuses to discard a concurrent new commit.
        tracking = "refs/remotes/origin/" + name
        old = git("for-each-ref", "--format=%(objectname)", tracking)
        if old and old != sha:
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


def install():
    if subprocess.run(["git", "config", "--get", "core.hooksPath"],
                      stdout=subprocess.DEVNULL).returncode != 1:
        raise ValueError("Existing core.hooksPath configured. Preserve the custom hooks.")
    directory = Path(git("rev-parse", "--git-common-dir")) / "hooks"
    directory.mkdir(exist_ok=True)
    # Copy reviewed code into Git's private directory. Never execute a hook
    # straight from a branch that has just been checked out.
    target = directory / "blit-policy.py"
    for p in [target, *(directory / name for name in HOOKS)]:
        if p.is_symlink() or (p.exists() and MARKER not in p.read_text(encoding="utf-8").splitlines()[:2]):
            raise ValueError(f"Refusing to replace an unrelated hook: {p}")
    target.write_text(MARKER + "\n" + Path(__file__).read_text(encoding="utf-8"),
                      encoding="utf-8", newline="\n")
    for name, command in HOOKS.items():
        lines = ["#!/bin/sh", MARKER]
        if name == "reference-transaction":
            lines += ['[ "$1" = committed ] || exit 0',
                      "grep -Eq ' refs/(heads|remotes/origin)/main$' || exit 0"]
        if name == "post-checkout":
            lines += ['[ "$3" = 1 ] && [ "$(git symbolic-ref -q HEAD)" = refs/heads/main ] || exit 0']
        if name != "commit-msg":
            lines += ['[ -n "$(git for-each-ref --count=1 --format="%(refname)" refs/heads/dev/)" ] || exit 0']
        lines += ["py=python", "command -v python >/dev/null 2>&1 || py=python3",
                  '"$py" -I "$(dirname "$0")/blit-policy.py" ' + command]
        if name != "commit-msg":
            lines += ["exit 0"]
        path = directory / name
        path.write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
        path.chmod(0o755)
    if "origin" in git("remote").splitlines():
        git("config", "--local", "remote.origin.prune", "true")
    print(f"Installed Blit hooks in {directory}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("install")
    commands.add_parser("check").add_argument("file", type=Path)
    commands.add_parser("check-pr").add_argument("event", type=Path)
    commands.add_parser("list")
    commands.add_parser("cleanup")
    args = parser.parse_args()
    try:
        if args.command == "install":
            install()
        elif args.command == "check-pr":
            check_pr(json.loads(args.event.read_text(encoding="utf-8")))
        elif args.command == "check":
            check_title(args.file.read_text(encoding="utf-8-sig").partition("\n")[0])
        else:
            cleanup(args.command == "cleanup")
    except (KeyError, TypeError, ValueError, OSError, subprocess.SubprocessError) as exc:
        sys.exit(f"Blit {args.command}: {exc}")
