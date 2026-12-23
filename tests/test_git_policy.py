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
        repo["active"]["nodes"].clear()
        repo["active"]["pageInfo"]["hasNextPage"] = True
        self.assertEqual(policy.eligible(repo, heads), {})

    def test_scope_cannot_fall_back_to_bulk_cleanup(self):
        with patch.dict(os.environ, BLIT_TASK_BRANCH="dev/one"), patch.object(policy, "local_heads") as scan:
            for branch, head in [(None, None), ("dev/one", None), ("dev/one", "bad"),
                                 ("dev/other", "a" * 40), ("main", "b" * 40)]:
                with self.subTest(branch=branch, head=head), self.assertRaises(ValueError):
                    policy.cleanup(True, branch, head)
            scan.assert_not_called()

    def test_detached_worktree_blocks_cleanup(self):
        with patch.object(policy, "git", return_value="worktree a\0detached\0"):
            self.assertEqual(policy.local_heads(), {})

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
            env.pop("BLIT_TASK_BRANCH", None)

            def run(*cmd, ok=True, deferred=False):
                result = subprocess.run(cmd, cwd=folder, env=env, capture_output=True, text=True)
                self.assertEqual(result.returncode == 0, ok, result.stderr)
                if deferred:
                    self.assertIn("deferred cleanup", result.stderr)
                return result.stdout.strip()
            run("git", "init", "-b", "main")
            run("git", "remote", "add", "origin", "https://github.com/retroSoC/blit.git")
            script = str(Path(policy.__file__).resolve())
            run(sys.executable, script, "install")
            run(sys.executable, script, "check-hooks")
            managed = Path(folder) / ".git/hooks/blit-policy.py"
            managed.write_text(policy.MARKER + "\n# stale\n", encoding="utf-8")
            run(sys.executable, script, "check-hooks", ok=False)
            self.assertIn("# stale", managed.read_text(encoding="utf-8"))
            run(sys.executable, script, "install")
            run("git", "commit", "--allow-empty", "-m", "untyped subject", ok=False)
            run("git", "commit", "--allow-empty", "-m", "feat: start")
            run("git", "switch", "-c", "dev/local")
            run("git", "commit", "--allow-empty", "-m", "fix: change")
            old = run("git", "rev-parse", "HEAD")
            run("git", "branch", "dev/other", old)
            for name in ("dev/local", "dev/other"):
                run("git", "update-ref", "refs/remotes/origin/" + name, old)
                run("git", "branch", "--set-upstream-to=origin/" + name, name)
            env["BLIT_TASK_BRANCH"] = "dev/local"
            run("git", "switch", "main", deferred=True)
            self.assertEqual(run("git", "branch", "--list", "dev/local"), "dev/local")

            run("git", "commit", "--allow-empty", "-m", "chore: squash")
            main = run("git", "rev-parse", "main")
            run("git", "update-ref", "refs/remotes/origin/main", main, deferred=True)
            fixture = snapshot()
            fixture["defaultBranchRef"]["target"]["oid"] = main
            pr = fixture["merged"]["nodes"][0]
            pr.update(headRefName="dev/local", headRefOid=old, mergeCommit={"oid": main})
            fixture["merged"]["nodes"].append(dict(pr, headRefName="dev/other"))
            # Use the disposable repository's config for all Git subprocesses.
            with chdir(folder), patch.dict(os.environ, env), redirect_stdout(StringIO()) as log, \
                    patch.object(policy, "repository_state", return_value=fixture):
                policy.cleanup(False, "dev/local", old)
                self.assertIn("Eligible: dev/local", log.getvalue())
                self.assertNotIn("dev/other", log.getvalue())
                policy.cleanup(True, "dev/local", main)
                self.assertEqual(policy.git("rev-parse", "dev/local"), old)
                policy.cleanup(True, "dev/local", old)
                policy.cleanup(True, "dev/local", old)
                self.assertEqual(policy.git("branch", "--list", "dev/local"), "")
                self.assertEqual(policy.git("rev-parse", "dev/other"), old)
                self.assertEqual(policy.git("rev-parse", "origin/dev/other"), old)
                self.assertEqual(policy.git("rev-parse", "main"), main)
                del os.environ["BLIT_TASK_BRANCH"]
                policy.cleanup(False)
                self.assertIn("Eligible: dev/other", log.getvalue())
