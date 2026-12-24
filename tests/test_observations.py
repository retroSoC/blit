# SPDX-License-Identifier: MIT
from contextlib import chdir
import json
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from metrics import collect, COUNTERS, deliveries, delivery_log, main as summarize, USAGE
from record_task import attach, delivery, record
from task_profile import profile_log


class Observations(unittest.TestCase):
    def setUp(self):
        self.observation = SimpleNamespace(task_id="isolated", kind="fixture", first_pass="no",
            started="2024-04-01T12:20:00+02:00", ready="2024-04-01T10:25:00Z",
            interventions=2, evidence="synthetic test", log=Path("build/000/test.jsonl"),
            **dict.fromkeys(COUNTERS, 0))

    def test_timer_and_duplicate(self):
        with tempfile.TemporaryDirectory() as tmp, chdir(tmp):
            args = self.observation
            self.assertEqual(record(args)["progress"]["needed_for_baseline"], 9)
            data = args.log.read_bytes()
            self.assertEqual(json.loads(data)["minutes"], 5)
            with self.assertRaisesRegex(ValueError, "Duplicate"):
                record(args)
            args.task_id = "another"
            args.ready = "2024-04-01T10:24:00Z"
            with self.assertRaisesRegex(ValueError, "order"):
                record(args)
            self.assertEqual(data, args.log.read_bytes())

    def test_invalid_paths_and_times(self):
        with tempfile.TemporaryDirectory() as tmp, chdir(tmp):
            args = self.observation
            for end in ("2024-04-01T10:15:00Z", "2024-04-01T10:25:00"):
                args.ready = end
                with self.assertRaises(ValueError):
                    record(args)
            args.log = Path("docs/leak.jsonl")
            with self.assertRaises(ValueError):
                record(args)
            self.assertFalse(args.log.exists())

    def test_nonoverlapping_window_and_zero_denominator(self):
        r = dict(kind="qa", minutes=10, first_pass=False, interventions=0, **dict.fromkeys(COUNTERS, 0))
        self.assertIsNone(collect([r]*9)["qa"]["baseline"])
        self.assertIsNone(collect([r]*19)["qa"]["change"])
        latest = dict(r, minutes=5, first_pass=True)
        result = collect([r]*10 + [dict(r, kind="other")] + [latest]*10)
        self.assertEqual(result["qa"]["change"]["median_minutes_reduction"], .5)
        self.assertIsNone(result["qa"]["change"]["interventions_reduction"])
        self.assertTrue(result["qa"]["change"]["first_pass_change"] == 1)
        self.assertIsNone(result["other"]["baseline"])
        with self.assertRaises(ValueError):
            collect([dict(r, minutes=float("nan"))])


class Deliveries(unittest.TestCase):
    def setUp(self):
        tmp = self.enterContext(tempfile.TemporaryDirectory())
        self.enterContext(chdir(tmp))
        self.args = SimpleNamespace(task_id="one", kind="prepared", first_pass="no",
            started="2024-04-01T12:20:00+02:00", ready="2024-04-01T10:25:00Z",
            interventions=0, evidence="https://github.com/retroSoC/blit/actions/runs/91",
            log=Path("build/000/tasks.jsonl"), audit=None, complete=7, category="engineering",
            accepted="2024-04-01T10:00:00Z", finished="2024-04-01T10:50:00Z", pages=167,
            verification="passed", cleanup="removed", **dict.fromkeys(COUNTERS, 0),
            **dict.fromkeys(USAGE))
        record(self.args)
        self.original = self.args.log.read_bytes()
        self.extra = delivery_log(self.args.log)
        self.pr = dict(number=7, created_at="2024-04-01T10:21:00Z", merged_at="2024-04-01T10:40:00Z",
                       head=dict(sha="b"*40, ref="dev/example", repo=dict(full_name="retroSoC/blit")),
                       base=dict(ref="main"))
        self.first = dict(id=91, run_attempt=1, conclusion="failure", event="pull_request",
                          path=".github/workflows/build.yml", head_branch="dev/example",
                          status="completed", head_sha="a"*40, created_at="2024-04-01T10:21:03Z",
                          updated_at="2024-04-01T10:24:20Z")
        self.final = dict(self.first, id=92, head_sha="b"*40, run_attempt=2, conclusion="success",
                          created_at="2024-04-01T10:27:00Z", updated_at="2024-04-01T10:39:00Z")
        responses = {"pulls/7": self.pr, "actions/runs/91/attempts/1": self.first,
                     "actions/workflows/build.yml/runs?event=pull_request&head_sha=" + "b"*40
                     + "&per_page=1": {"workflow_runs": [self.final]}}
        self.responses = responses
        self.enterContext(patch("record_task.api", side_effect=responses.__getitem__))

    def successful_attempt(self):
        self.first.update(head_sha=self.pr["head"]["sha"], conclusion="success",
                          updated_at="2024-04-01T10:25:01Z")
        self.final.update(self.first, updated_at="2024-04-01T10:25:00Z")
        self.responses["actions/runs/91"] = self.final
        task = json.loads(self.original)
        self.args.log.write_text(json.dumps(dict(task, first_pass=True)) + "\n")
        jobs = [dict(name=name, run_id=91, run_attempt=1, head_sha=self.first["head_sha"],
                     status="completed", conclusion="success", completed_at=self.final["updated_at"])
                for name in ("blit/equivalence", "blit/verify")]
        jobs[0]["completed_at"] = "2024-04-01T10:22:00Z"
        self.responses["actions/runs/91/attempts/1/jobs"] = dict(total_count=2, jobs=jobs)
        return jobs

    def test_delayed_attempt_update_requires_exact_job_time(self):
        self.successful_attempt()
        raw = self.args.log.read_bytes()
        with patch.dict(vars(self.args), audit=7, complete=None):
            self.assertEqual(delivery(self.args)["first"]["completed"], self.final["updated_at"])
        sample = delivery(self.args)["sample"]
        self.assertEqual(sample["first_ci_seconds"], 237)
        self.assertEqual(self.args.log.read_bytes(), raw)
        self.assertEqual(delivery(self.args)["sample"], sample)

    def test_late_observation_still_uses_confirmed_run_time(self):
        self.successful_attempt()
        task = json.loads(self.args.log.read_text())
        self.args.log.write_text(json.dumps(dict(task, ready="2024-04-01T10:26:00Z")))
        self.assertEqual(delivery(self.args)["sample"]["first_ci_seconds"], 237)

    def test_reject_ambiguous_completion(self):
        jobs = self.successful_attempt()
        for obj, field, value in [
            (self.final, "run_attempt", 2), (self.final, "head_sha", "a"*40),
            (self.final, "id", 92), (jobs[1], "run_id", 92), (jobs[1], "run_attempt", 2),
            (jobs[0], "head_sha", "c"*40), (jobs[0], "name", "unrelated"),
            (jobs[1], "completed_at", "2024-04-01T10:24:59Z"), (jobs[1], "completed_at", None),
            (jobs[0], "conclusion", "skipped"), (jobs[0], "status", "cancelled"),
            (self.responses["actions/runs/91/attempts/1/jobs"], "total_count", 3),
        ]:
            with self.subTest(field=field, value=value), patch.dict(obj, {field: value}):
                with self.assertRaises(ValueError):
                    delivery(self.args)
                self.assertFalse(self.extra.exists())

    def test_preserve_first_failure_and_deduplicate(self):
        self.args.input_tokens, self.args.cached_input_tokens = 80, 30
        self.args.status_queries = 0
        sample = delivery(self.args)["sample"]
        self.assertFalse(sample["first_pass"])
        self.assertEqual((sample["minutes"], sample["first_ci_seconds"]), (40, 197))
        self.assertEqual((sample["merge_wait_seconds"], sample["post_merge_seconds"]), (60, 600))
        self.assertEqual(delivery(self.args)["sample"], sample)
        self.assertEqual(self.args.log.read_bytes(), self.original)
        saved = json.loads(self.extra.read_text(encoding="utf-8"))
        self.assertEqual((saved["first"]["run"], saved["final"]["attempt"]), (91, 2))
        report = summarize(SimpleNamespace(log=self.args.log, evals=None))
        group, = report["deliveries"]
        self.assertEqual(group["total"]["input_tokens"], dict(observed=1, median=80))
        self.assertEqual(group["total"]["output_tokens"], dict(observed=0, median=None))
        self.assertEqual(group["total"]["status_queries"], dict(observed=1, median=0))
        self.args.status_queries = 2
        with self.assertRaisesRegex(ValueError, "Conflicting"):
            delivery(self.args)

    def test_invalid_or_missing_evidence_does_not_write(self):
        for obj, field, value in [
            (self.pr, "created_at", "2024-04-01T10:26:00Z"), (self.first, "run_attempt", 2),
            (self.first, "conclusion", "cancelled"), (self.first, "conclusion", "success"),
            (self.final, "head_sha", "a"*40), (self.final, "conclusion", "failure"),
            (self.final, "head_branch", "dev/other"), (self.final, "event", "push"),
            (self.pr, "merged_at", None), (vars(self.args), "accepted", "2024-04-01T10:00:00"),
            (vars(self.args), "cached_input_tokens", 1), (vars(self.args), "read_bytes", -1),
        ]:
            with self.subTest(field=field, value=value), patch.dict(obj, {field: value}):
                with self.assertRaises(ValueError):
                    delivery(self.args)
        self.assertFalse(self.extra.exists())
        self.assertEqual(self.original, self.args.log.read_bytes())

    def profile(self, **changes):
        return dict(dict(task_id="one", head="b"*40, toolchain="python-3.13", rounds=1,
                         phases=[["tests", "2024-04-01T10:10:00Z", "2024-04-01T10:20:00Z"],
                                 ["evaluation", "2024-04-01T12:15:00+02:00", "2024-04-01T10:25:00Z"],
                                 ["tests", "2024-04-01T10:19:00Z", "2024-04-01T10:22:00Z"],
                                 ["tests", "2024-04-01T10:28:00Z", "2024-04-01T10:29:00Z"]],
                         usage=dict(scope="unknown", source="desktop", reason="client-unavailable",
                                    evaluation=dict(input_tokens=55, cached_input_tokens=40, output_tokens=3))),
                    **changes)

    def test_late_profile_preserves_history_and_overlap(self):
        delivery(self.args)
        original = self.extra.read_bytes()
        args = self.args
        args.profile = Path("build/000/late.json")
        args.profile.write_text(json.dumps(self.profile()))
        self.assertNotIn("workloads", summarize(SimpleNamespace(log=args.log, evals=None))["deliveries"][0])
        sample = attach(args)["sample"]
        self.assertEqual(sample["phase_tests_seconds"], 780)
        self.assertEqual(sample["measured_seconds"], 960)
        self.assertEqual(sample["measured_pre_pr_seconds"], 660)
        self.assertEqual(attach(args)["sample"], sample)
        report, = summarize(SimpleNamespace(log=args.log, evals=None))["deliveries"]
        self.assertEqual(report["workloads"][0]["rounds"], 1)
        self.assertEqual(report["total"]["total_tokens"]["observed"], 0)
        self.assertEqual(report["total"]["evaluation_input_tokens"]["median"], 55)
        self.assertEqual(self.extra.read_bytes(), original)
        self.assertEqual(args.log.read_bytes(), self.original)
        args.profile.write_text(json.dumps(self.profile(rounds=2)))
        with self.assertRaisesRegex(ValueError, "Conflicting"):
            attach(args)

    def test_scopes_and_cached_input(self):
        delivery(self.args)
        task, item = json.loads(self.original), json.loads(self.extra.read_bytes())
        values = lambda x: dict(input_tokens=x, cached_input_tokens=x//2, output_tokens=x//4)
        for usage in [dict(scope="inclusive", source="client", task=values(40), evaluation=values(8)),
                      dict(scope="separate", source="client", primary=values(20),
                           children=values(12), evaluation=values(8))]:
            report, = deliveries([task], [item], [self.profile(usage=usage)])
            self.assertEqual(report["total"]["total_tokens"]["median"], 50)
            self.assertEqual(report["total"]["uncached_input_tokens"]["median"], 20)
            self.assertEqual(report["total"]["evaluation_input_tokens"]["median"], 8)

    def test_invalid_profiles_do_not_append(self):
        delivery(self.args)
        args = self.args
        args.profile = Path("build/000/profile.json")
        m = self.profile()
        counts = m["usage"]["evaluation"]
        usage = dict(source="test", scope="inclusive", task=counts)
        for data in [dict(m, task_id="other"), dict(m, head="a"*40), dict(m, raw="exclude"),
                     dict(m, rounds=-1), dict(m, phases=[m["phases"][0]]),
                     dict(m, phases=[["evaluation", "2024-04-01T09:00Z", "2024-04-01T10:20Z"]]),
                     dict(m, usage=dict(usage, task=dict(counts, output_tokens=True))),
                     dict(m, usage=dict(usage, task=dict(counts, cached_input_tokens=56))),
                     dict(m, usage=dict(usage, evaluation=dict(counts, cached_input_tokens=10))),
                     dict(m, usage=dict(usage, primary=counts)),
                     dict(m, usage=dict(scope="separate", source="test", primary=counts)),
                     dict(m, usage=dict(scope="unknown", source="test"))]:
            args.profile.write_text(json.dumps(data))
            with self.subTest(case=data), self.assertRaises(ValueError):
                attach(args)
            self.assertFalse(profile_log(args.log).exists())

    def test_workload_groups_and_legacy_conflicts(self):
        delivery(self.args)
        task, item = json.loads(self.original), json.loads(self.extra.read_bytes())
        m = self.profile()
        for profiles in [[m, m], [dict(m, task_id="other")]]:
            with self.assertRaises(ValueError):
                deliveries([task], [item], profiles)
        with self.assertRaises(ValueError):
            deliveries([task], [dict(item, usage=dict(input_tokens=1))], [m])
        ids = ["old", "one", "two", "three"]
        group, = deliveries([dict(task, task_id=i) for i in ids], [dict(item, task_id=i) for i in ids],
                            [m, dict(m, task_id="two", rounds=2), dict(m, task_id="three", toolchain="alt")])
        self.assertEqual(len(group["workloads"]), 3)
        self.assertEqual(group["total"]["phase_tests_seconds"]["observed"], 3)
        self.assertEqual(group["total"]["tasks"], 4)

    def test_audit_and_comparable_groups(self):
        self.args.audit, self.args.complete = 7, None
        self.assertEqual(delivery(self.args)["first"]["run"], 91)
        self.assertFalse(self.extra.exists())
        self.args.audit, self.args.complete = None, 7
        self.args.input_tokens, self.args.cached_input_tokens, self.args.output_tokens = 70, 30, 10
        delivery(self.args)
        data = json.loads(self.extra.read_text(encoding="utf-8"))
        rows = [dict(json.loads(self.original), task_id=str(i)) for i in range(21)]
        items = [dict(data, task_id=str(i), pages=167 if i < 20 else 120) for i in range(21)]
        regular, shorter = deliveries(rows, items)
        self.assertEqual(regular["total"]["total_tokens"], dict(observed=20, median=80))
        self.assertEqual(regular["change"]["median_minutes_reduction"], 0)
        self.assertIsNone(regular["change"]["interventions_reduction"])
        self.assertIsNone(shorter["change"])
        with self.assertRaises(ValueError):
            deliveries(rows, [items[0], items[0]])
