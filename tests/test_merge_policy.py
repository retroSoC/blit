# SPDX-License-Identifier: MIT
"""Exercise the real decision paths with a strictly local GitHub substitute."""
from datetime import datetime, timedelta, timezone
import json
import os
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import controlled_merge as control
from merge_policy import BASE, CHECK, CI, CONTROL, REPO, Denied, grant, classify

HEAD, MAIN, TESTED, FINAL = (letter * 40 for letter in "abcd")
DIGEST = "e" * 64


class PolicyTests(unittest.TestCase):
    def setUp(self):
        now = datetime.now(timezone.utc)
        self.auth = dict(id="trial", enabled=True, repository=REPO, authors=[10], reviewers=[20],
                         levels=["L1", "L2"], starts=(now - timedelta(hours=1)).isoformat(),
                         expires=(now + timedelta(hours=1)).isoformat())
        self.pr = dict(number=42, state="open", merged=False, draft=False, mergeable=True,
                       mergeable_state="clean", merge_commit_sha=TESTED, commits=1,
                       head=dict(repo=dict(full_name=REPO), sha=HEAD),
                       base=dict(repo=dict(full_name=REPO), ref=BASE, sha=MAIN),
                       user=dict(id=10), changed_files=1)
        self.run = dict(actor={"id":10}, triggering_actor={"id":10}, event="pull_request", head_sha=HEAD, head_repository={"full_name":REPO},
                        workflow_id=9, id=11, run_attempt=1, status="completed", conclusion="success",
                        path=CI, pull_requests=[dict(number=42, head={"sha":HEAD}, base={"sha":MAIN})])
        self.jobs = [dict(name=name, run_id=11, run_attempt=1, conclusion="success",
                          status="completed", check_run_url=f"checks/{i}")
                     for i, name in enumerate((CHECK, "blit/equivalence"))]
        self.artifact = dict(name=f"blit-000-{TESTED}-same-{DIGEST}-1", expired=False)
        self.reviews = []
        self.files = [dict(filename="README.md", status="modified", sha="f"*40)]
        self.tree = dict(truncated=False, tree=[dict(path="README.md", mode="100644",
                                                    type="blob", sha="f"*40)])
        self.api_data = {
            "branches/main": dict(protected=True, commit={"sha":MAIN}),
            "rules/branches/main": [
                dict(type="pull_request", parameters=dict(required_review_thread_resolution=True)),
                dict(type="required_status_checks", parameters=dict(
                    strict_required_status_checks_policy=True,
                    required_status_checks=[dict(context=CHECK, integration_id=control.APP)]))],
            "pulls/42": self.pr,
            "pulls/42/commits?per_page=100": [dict(sha=HEAD, author={"id":10}, committer={"id":10})],
            "pulls/42/files?per_page=100": self.files,
            f"git/trees/{HEAD}?recursive=1": self.tree,
            "actions/workflows/build.yml": dict(path=CI, state="active", id=9),
            f"actions/workflows/build.yml/runs?event=pull_request&head_sha={HEAD}&per_page=100":
                dict(total_count=1, workflow_runs=[self.run]),
            "actions/runs/11/attempts/1/jobs?per_page=100": dict(total_count=2, jobs=self.jobs),
            "actions/runs/11/artifacts?per_page=100": dict(total_count=1, artifacts=[self.artifact]),
            "pulls/42/reviews?per_page=100": self.reviews,
            "actions/workflows/controlled-merge.yml": dict(state="active"),
        }
        for i, job in enumerate(self.jobs):
            self.api_data[f"check-runs/{i}"] = dict(app=dict(id=control.APP), head_sha=HEAD,
                                                    name=job["name"], conclusion="success")
        for name, fn in (("api", self.api_data.__getitem__), ("items", self.api_data.__getitem__),
                         ("git", lambda *args: MAIN if args[0] == "rev-parse" else "")):
            p = patch.object(control, name, side_effect=fn)
            p.start()
            self.addCleanup(p.stop)
        mock = patch.object(control, "gh", side_effect=self.fake_merge)
        self.calls = mock.start()
        self.addCleanup(mock.stop)
        env = patch.dict(os.environ, dict(GITHUB_ACTIONS="true", GITHUB_REPOSITORY=REPO,
            GITHUB_REF="refs/heads/main", GITHUB_EVENT_NAME="schedule",
            GITHUB_WORKFLOW_REF=f"{REPO}/{CONTROL}@refs/heads/main", BLIT_WRITE="true",
            BLIT_GRANT=json.dumps(self.auth)), clear=True)
        env.start()
        self.addCleanup(env.stop)

    def fake_merge(self, *args):
        self.pr.update(merged=True, merge_commit_sha=FINAL)

    def layout(self):
        self.files[0]["filename"] = self.tree["tree"][0]["path"] = "templates/theme.typ"

    def approve(self):
        evidence = dict(repository=REPO, pr=42, base=MAIN, head=HEAD, tested=TESTED, run=11,
                        attempt=1, comparison=DIGEST, verdict="equivalent")
        self.reviews.append(dict(state="APPROVED", user={"id":20}, commit_id=HEAD,
                                 id=77, body=json.dumps(evidence)))

    def snapshot(self):
        return control.fingerprint(control.evaluate(42, os.environ["BLIT_GRANT"]))

    def assert_merge(self):
        self.assertEqual(control.merge(42, self.snapshot()), FINAL)
        self.calls.assert_called_once_with("pr", "merge", "42", "--repo", REPO, "--squash",
                                           "--match-head-commit", HEAD)

    def test_authorized_docs(self):
        self.assert_merge()

    def test_layout_evidence_never_authorizes_a_write(self):
        self.layout()
        with self.assertRaisesRegex(Denied, "independent review required"):
            self.snapshot()
        self.approve()
        expected = self.snapshot()
        with self.assertRaisesRegex(Denied, "L2 requires manual delivery"):
            control.merge(42, expected)
        self.calls.assert_not_called()

    def test_approved_layout_report_emits_no_writer_outputs(self):
        from types import SimpleNamespace
        self.layout()
        self.approve()
        self.api_data["pulls?base=main&state=open&per_page=100"] = [{"number": 42}]
        with patch.object(control, "output") as emit:
            report = control.main(SimpleNamespace(apply=None))
            emit.assert_not_called()
        self.assertEqual(report["decisions"], [{"pr": 42, "manual": "L2 requires manual delivery"}])
        self.calls.assert_not_called()

    def test_classification(self):
        self.assertEqual(classify(["tests/fixtures/data/test.json"]), "L1")
        self.assertEqual(classify(["README.md","templates/components.typ"]), "L2")
        for path in ["AGENTS.md", ".github/workflows/build.yml", "scripts/build.py", "LICENSE",
                     "tests/fixtures/data/run.py", "issues/000/main.typ", "fonts/manifest.json"]:
            with self.assertRaises(Denied):
                classify(["README.md", path])

    def test_malformed_expired_and_disabled(self):
        now = datetime.now(timezone.utc)
        for override in [{"enabled":False}, {"enabled":"false"}, {"authors":[]}, {"repository":"fork"},
                         {"expires":now.isoformat()}, {"starts":(now+timedelta(minutes=1)).isoformat()},
                         {"levels":["L3"]}, {"expires":"invalid"}]:
            with self.subTest(override=override), self.assertRaises(ValueError):
                grant(json.dumps({**self.auth, **override}), now)
        for raw in ["", "bad", "{}"]:
            with self.assertRaises((ValueError, KeyError)):
                grant(raw)
        self.calls.assert_not_called()

    def test_refuse_unsafe_inputs(self):
        expected = self.snapshot()
        for obj, key, bad in [
            (self.run["actor"], "id", 88), (self.run["triggering_actor"], "id", 90),
            (self.api_data["pulls/42/commits?per_page=100"][0], "author", None),
            (self.files[0], "status", "removed"),
            (self.pr, "draft", True), (self.pr, "mergeable_state", "blocked"),
            (self.pr["head"]["repo"], "full_name", "someone/fork"),
            (self.api_data["branches/main"], "protected", False),
            (self.pr["user"], "id", 12), (self.pr["base"], "sha", FINAL),
            (self.pr, "changed_files", 2), (self.files[0], "status", "renamed"),
            (self.tree, "truncated", True), (self.tree["tree"][0], "mode", "120000"),
            (self.api_data["check-runs/0"]["app"], "id", 12),
            (self.run, "workflow_id", 99), (self.run, "status", "queued"),
            (self.run["pull_requests"][0]["base"], "sha", FINAL),
            (self.run, "head_sha", FINAL), (self.jobs[0], "run_attempt", 2),
            (self.jobs[0], "conclusion", "skipped"), (self.jobs[1], "conclusion", "neutral"),
            (self.artifact, "expired", True), (self.artifact, "name", "bogus"),
            (os.environ, "BLIT_WRITE", "false"), (os.environ, "GITHUB_REF", "refs/heads/other"),
            (self.api_data["actions/workflows/controlled-merge.yml"], "state", "disabled_manually"),
        ]:
            with self.subTest(key=key, bad=bad), patch.dict(obj, {key:bad}), self.assertRaises(Denied):
                control.merge(42, expected)
        with self.assertRaises(Denied):
            control.merge(42, "stale")
        self.calls.assert_not_called()

    def test_review_binding(self):
        self.layout()
        self.approve()
        self.snapshot()
        for override in [dict(user={"id":10}), dict(state="DISMISSED"), dict(commit_id=FINAL),
                         dict(state="CHANGES_REQUESTED"), dict(body="{}"), dict(body="Looks good")]:
            with self.subTest(override=override), patch.dict(self.reviews[0], override), self.assertRaises(Denied):
                self.snapshot()
        self.calls.assert_not_called()

    def test_queue_or_ambiguous_check(self):
        rules = self.api_data["rules/branches/main"]
        rules.append(dict(type="merge_queue"))
        with self.assertRaises(Denied):
            self.snapshot()
        rules.pop()
        rules[1]["parameters"]["required_status_checks"].append(dict(context=CHECK, integration_id=11))
        with self.assertRaises(Denied):
            self.snapshot()

    def test_bad_first_candidate_does_not_stop_report(self):
        from types import SimpleNamespace
        ok = control.evaluate(42, os.environ["BLIT_GRANT"])
        with patch.object(control, "items", return_value=[{"number":41}, {"number":42}]), \
             patch.object(control, "evaluate", side_effect=[KeyError("user"), ok]):
            report = control.main(SimpleNamespace(apply=None))
        self.assertEqual(report["decisions"][0]["pr"], 41)
        self.assertEqual(report["decisions"][1]["level"], "L1")
        self.calls.assert_not_called()

    def test_revoked_or_changed_grant(self):
        expected = self.snapshot()
        with patch.dict(os.environ, BLIT_GRANT=json.dumps(dict(self.auth, id="different"))):
            with self.assertRaises(Denied):
                control.merge(42, expected)
        with patch.dict(os.environ, BLIT_GRANT=""):
            with self.assertRaises(Denied):
                control.merge(42, expected)
        self.calls.assert_not_called()

    def test_authorized_host_uses_only_exact_receipt(self):
        import register_review
        from types import SimpleNamespace
        self.layout()
        args = SimpleNamespace(pr=42, submit=False)
        self.assertFalse(register_review.register(args)["submitted"])
        self.assertFalse(self.calls.called)
        args.submit, args.record = True, "dummy"
        with patch("register_review.read_json", return_value={"verdict": "equivalent"}), \
             patch("register_review.subprocess.run") as post:
            with self.assertRaises(Denied):
                register_review.register(args)
            post.assert_not_called()

    def test_report_only_emits_only_current_eligible_decisions(self):
        from types import SimpleNamespace
        args = SimpleNamespace(apply=None)
        os.environ["BLIT_WRITE"] = "false"
        self.api_data["pulls?base=main&state=open&per_page=100"] = [{"number":42}]
        with patch.object(control, "output") as emit:
            with patch.dict(os.environ, BLIT_GRANT=""):
                self.assertEqual(control.main(args)["decisions"], [])
            for target, change in [
                (self.run, dict(status="in_progress")),
                (self.run, dict(head_sha=FINAL)),
                (self.pr["base"], dict(sha=FINAL)),
                (self.jobs[0], dict(conclusion="failure")),
                (self.pr["user"], dict(id=21)),
                (self.files[0], dict(filename="scripts/build.py")),
            ]:
                with self.subTest(change=change), patch.dict(target, change):
                    self.assertIn("manual", control.main(args)["decisions"][0])
            emit.assert_not_called()
            allowed, = control.main(args)["decisions"]
            self.assertEqual(allowed["level"], "L1")
            emit.assert_any_call("decision", control.fingerprint(allowed))
            with self.assertRaisesRegex(Denied, "writes disabled"):
                control.merge(42, control.fingerprint(allowed))
        self.calls.assert_not_called()

    def test_review_host_identity_and_stale_evidence(self):
        import register_review
        from types import SimpleNamespace
        self.layout()
        args = SimpleNamespace(pr=42, submit=False)
        record = register_review.register(args)["expected"]
        args.submit, args.record = True, "synthetic"
        with patch("register_review.gh", return_value='{"id":10}'), \
             patch("register_review.read_json", return_value=record), \
             patch("register_review.subprocess.run") as post:
            with self.assertRaisesRegex(Denied, "Independent reviewer"):
                register_review.register(args)
            post.assert_not_called()
        with patch("register_review.gh", return_value='{"id":20}'), \
             patch("register_review.read_json", return_value=record), \
             patch("register_review.subprocess.run") as post:
            post.return_value.stdout = json.dumps(dict(commit_id=HEAD, state="APPROVED",
                                                       id=999, html_url="https://example.invalid"))
            self.assertTrue(register_review.register(args)["submitted"])
            payload = json.loads(post.call_args.kwargs["input"])
            self.assertEqual(payload["commit_id"], HEAD)
            self.assertEqual(json.loads(payload["body"]), record)
            self.reviews.append(dict(id=999, user={"id":20}, commit_id=HEAD,
                                     state="APPROVED", body=payload["body"]))
            self.snapshot()
            with patch.dict(self.artifact, name=f"blit-000-{TESTED}-same-{'9'*64}-1"):
                with self.assertRaisesRegex(Denied, "conflicting review receipt"):
                    self.snapshot()
            post.assert_called_once()
        self.calls.assert_not_called()

    def test_last_moment_head_or_base_change(self):
        expected = self.snapshot()
        for field in ("head", "base"):
            reads = []
            def refresh(path):
                if path == "pulls/42":
                    reads.append(path)
                    if len(reads) == 2:
                        return {**self.pr, field: dict(self.pr[field], sha=FINAL)}
                return self.api_data[path]
            with self.subTest(field=field), patch.object(control, "api", side_effect=refresh):
                with self.assertRaises(Denied):
                    control.merge(42, expected)
            self.assertEqual(len(reads), 2)
            self.calls.assert_not_called()
