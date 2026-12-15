# SPDX-License-Identifier: MIT
import os
from contextlib import chdir, redirect_stdout
from io import StringIO
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import git_policy as policy


def snapshot():
    return {"defaultBranchRef": {"name": "main", "target": {"oid": "merged"}},
            "active": {"pageInfo": {"hasNextPage": False}, "nodes": []},
            "merged": {"nodes": [dict(headRepository={"nameWithOwner": policy.REPO},
                                     headRefName="dev/test", headRefOid="verified",
                                     headRef=None, mergeCommit={"oid": "merged"})]}}


class GitPolicyTests(unittest.TestCase):
    def test_titles(self):
        for subject in ("feat: add a tool", "chore: sync tests", "fix: align columns",
                        "docs(build): update commands", "refactor!: simplify hooks"):
            policy.check_title(subject)
        for subject in ("Update files", "feat/chore/fix: example", "feat:", "fix:   ",
                        "chore:missing space", "title\nfix: body"):
            with self.subTest(subject=subject), self.assertRaises(ValueError):
                policy.check_title(subject)

    def test_pr_and_authored_commits(self):
        pr = dict(title="chore: update tooling", base={"sha": "a" * 40}, head={"sha": "b" * 40})
        with patch.object(policy, "git", return_value="fix: compare outputs\nfeat: add checks"):
            policy.check_pr({"pull_request": pr})
        with patch.object(policy, "git", return_value="untyped"), self.assertRaises(ValueError):
            policy.check_pr({"pull_request": pr})
        with self.assertRaises(ValueError):
            policy.check_pr({"pull_request": dict(pr, title="Update tooling")})

    def test_only_removed_same_repository_heads(self):
        repo = snapshot()
        heads = {"dev/test": "verified"}
        self.assertEqual(policy.eligible(repo, heads), {"dev/test": "merged"})
        self.assertEqual(policy.eligible(repo, {"dev/test": "new"}), {})
        for change in (dict(headRef={"target": {"oid": "verified"}}),
                       dict(headRepository=None), dict(headRepository={"nameWithOwner": "fork/blit"}),
                       dict(mergeCommit=None), dict(headRefName="main")):
            with patch.dict(repo["merged"]["nodes"][0], change):
                self.assertEqual(policy.eligible(repo, heads), {})
        repo["active"]["nodes"].append(dict(baseRefName="dev/test", headRefName="dev/later"))
        self.assertEqual(policy.eligible(repo, heads), {})

    def test_no_cleanup_of_other_worktrees_or_untracked_branches(self):
        responses = ["worktree a\0branch refs/heads/main\0\0worktree b\0branch refs/heads/dev/test\0",
                     "refs/heads/dev/test\tverified\trefs/remotes/origin/dev/test\n"
                     "refs/heads/dev/other\tother\t\n"
                     "refs/heads/dev/ok\tgood\trefs/remotes/origin/dev/ok"]
        with patch.object(policy, "git", side_effect=responses):
            self.assertEqual(policy.local_heads(), {"dev/ok": "good"})

    def test_real_git_hooks_in_disposable_repository(self):
        with tempfile.TemporaryDirectory() as folder:
            env = dict(os.environ, GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull,
                       GIT_CONFIG_COUNT="0",
                       GIT_AUTHOR_NAME="Test", GIT_COMMITTER_NAME="Test",
                       GIT_AUTHOR_EMAIL="test@example.invalid", GIT_COMMITTER_EMAIL="test@example.invalid")
            def run(*cmd, ok=True):
                result = subprocess.run(cmd, cwd=folder, env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode == 0, ok, result.stderr)
                return result.stdout.strip()
            run("git", "init", "-b", "main")
            run("git", "remote", "add", "origin", "https://github.com/retroSoC/blit.git")
            run(sys.executable, str(Path(policy.__file__).resolve()), "install")
            run("git", "commit", "--allow-empty", "-m", "untyped subject", ok=False)
            run("git", "commit", "--allow-empty", "-m", "feat: start")
            run("git", "switch", "-c", "dev/local")
            run("git", "commit", "--allow-empty", "-m", "fix: change")
            old = run("git", "rev-parse", "HEAD")
            run("git", "switch", "main")
            self.assertEqual(run("git", "branch", "--list", "dev/local"), "dev/local")

            run("git", "commit", "--allow-empty", "-m", "chore: squash")
            main = run("git", "rev-parse", "main")
            run("git", "update-ref", "refs/remotes/origin/main", main)
            run("git", "update-ref", "refs/remotes/origin/dev/local", old)
            run("git", "branch", "--set-upstream-to=origin/dev/local", "dev/local")
            fixture = snapshot()
            fixture["defaultBranchRef"]["target"]["oid"] = main
            pr = fixture["merged"]["nodes"][0]
            pr.update(headRefName="dev/local", headRefOid=old, mergeCommit={"oid": main})
            # Use the disposable repository's config for all Git subprocesses.
            with chdir(folder), patch.dict(os.environ, env), redirect_stdout(StringIO()), \
                    patch.object(policy, "repository_state", return_value=fixture):
                policy.cleanup(False)
                self.assertEqual(policy.git("rev-parse", "dev/local"), old)
                policy.cleanup(True)
                self.assertEqual(policy.git("branch", "--list", "dev/local"), "")
                self.assertEqual(policy.git("rev-parse", "main"), main)
