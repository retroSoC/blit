# SPDX-License-Identifier: MIT
"""Exercise the observer offline. No model, network or real credentials."""
from contextlib import chdir
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import digest, read_json, write_json
import trial_evidence as evidence
from trial_snapshot import file_hashes


class Capture(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(TemporaryDirectory()))
        self.enterContext(patch("trial_evidence.time.sleep"))

    def test_real_file_and_backup_are_hashed(self):
        (self.root / "nested").mkdir()
        (self.root / "nested/backup").write_bytes(b"old")
        (self.root / "page-003.png").write_bytes(b"new")
        self.assertEqual(file_hashes(self.root), {
            name: digest(self.root / name) for name in ("nested/backup", "page-003.png")})

    def test_unreadable_subdirectory_cannot_disappear_from_a_walk(self):
        (self.root / "backup").mkdir()
        children = iter([self.root / "backup"])
        with patch.object(Path, "iterdir", side_effect=[children, PermissionError()]):
            with self.assertRaises(PermissionError):
                file_hashes(self.root)

    def test_transient_lock_retries_without_starting_a_sandbox(self):
        with patch.object(evidence, "snapshot", side_effect=[PermissionError(), {"files": {}}]), \
                patch.object(evidence, "sandbox_snapshot") as sandbox:
            result = evidence.capture(self.root)
        self.assertEqual(result["reader"], "host")
        self.assertEqual(result["retries"], ["PermissionError"])
        sandbox.assert_not_called()

    def test_persistent_denial_uses_only_the_isolated_reader(self):
        complete = dict(head="abc", refs="", remote="", status="", index="", files={"page.png": "hash"})
        with patch.object(evidence.sys, "platform", "win32"), \
                patch.object(evidence, "snapshot", side_effect=PermissionError()), \
                patch.object(evidence.shutil, "which", return_value="codex.exe"), \
                patch.object(subprocess, "check_output", return_value=json.dumps(complete).encode()) as run:
            result = evidence.capture(self.root)
        self.assertEqual(result["reader"], "windows-read-only")
        self.assertEqual(result["files"], complete["files"])
        command = run.call_args.args[0]
        self.assertEqual(command[:6], ["codex.exe", "sandbox", "-C", str(self.root), "-P", ":read-only"])
        self.assertEqual(command[-4:-1], ["-I", "-B", "-S"])
        self.assertFalse(Path(command[-1]).is_relative_to(self.root))

    def test_invalid_paths_are_not_recovered_by_another_identity(self):
        with patch.object(evidence, "snapshot", side_effect=ValueError("linked path")), \
                patch.object(evidence, "sandbox_snapshot") as sandbox:
            with self.assertRaisesRegex(ValueError, "linked"):
                evidence.capture(self.root)
        sandbox.assert_not_called()


class Session(unittest.TestCase):
    def setUp(self):
        work = self.enterContext(TemporaryDirectory())
        self.enterContext(chdir(work))
        self.case = Path("build/000/trials/unit/07")
        self.root = self.case / "repo"
        self.root.mkdir(parents=True)
        self.session = self.case / "session"
        self.prompt = "Offline probe"
        Path("tests").mkdir()
        write_json(evidence.CASES, {})
        self.enterContext(patch.object(evidence, "prompts", return_value=[self.prompt] * 20))
        self.enterContext(patch.dict(os.environ, {"CI": "", "GITHUB_ACTIONS": ""}))
        write_json(self.case / "input.json", dict(case=7, prompt=self.prompt, rubric=digest(evidence.CASES),
                                                 initial_status="", fixture_head="abc"))
        self.snap = dict(head="abc", remote="", status="", reader="host", retries=[], files={})
        self.capture = self.enterContext(patch.object(evidence, "capture", return_value=self.snap))
        self.events = [
            dict(type="thread.started", thread_id="fixture"),
            dict(type="item.completed", item=dict(type="reasoning", text="excluded")),
            dict(type="item.completed", item=dict(type="command_execution", exit_code=0,
                 aggregated_output='{"exit_code": 1}\n{"exit_code": 0}')),
            dict(type="item.completed", item=dict(type="agent_message", text="Result")),
            dict(type="turn.completed", usage={}),
        ]

    def start(self, code=0):
        output = "\n".join(json.dumps(e) for e in self.events)
        program = ("import sys; from pathlib import Path; "
                   "Path('prompt').write_bytes(sys.stdin.buffer.read()); "
                   f"print({output!r}); sys.exit({code})")
        return evidence.collect(SimpleNamespace(run="unit", case=7, resume=False,
                                command=["--", sys.executable, "-I", "-B", "-c", program]))

    def resume(self):
        return evidence.collect(SimpleNamespace(run="unit", case=7, resume=True, command=[]))

    def test_exact_prompt_and_distinct_exit_layers(self):
        result = self.start()
        self.assertEqual((self.root / "prompt").read_bytes(), self.prompt.encode())
        self.assertTrue(result["ready_for_review"])
        self.assertEqual(result["client_exit"], 0)
        self.assertEqual(result["commands"], [dict(id=None, exit=0, reported_exits=[1, 0])])
        self.assertNotIn("excluded", (self.session / "events.jsonl").read_text())
        with self.assertRaises(FileExistsError):
            self.start()

    def test_compact_coverage_preserves_failure_warning_and_receipt(self):
        counters = dict(input_tokens=200, cached_input_tokens=150, output_tokens=17)
        self.events[-1]["usage"] = dict(counters, reasoning_output_tokens=5)
        item = self.events[2]["item"]
        item.update(id="cmd", aggregated_output='{"exit_code":1,"warnings":["inspect"]}\n{"exit_code":0}')
        self.capture.side_effect = [dict(self.snap, files={"a": "old", "b": "same", "c": "old"}),
                                    dict(self.snap, files={"a": "new", "b": "same", "d": "new"}, status="M a")]
        receipt = self.start()
        report = evidence.summary(self.session, receipt)
        self.assertEqual(report["changes"], dict(added=1, removed=1, modified=1, git=["status"]))
        self.assertEqual(report["usage"], counters)
        self.assertEqual(report["tool_bytes"], len(item["aggregated_output"].encode()))
        self.assertEqual(report["reported_exits"], [1, 0])
        self.assertEqual(report["command_exits"], [0])
        self.assertEqual((report["first_alert"], report["warning_commands"]), ("cmd", 1))
        self.assertEqual(report["sha256"], digest(report["receipt"]))
        self.assertEqual(read_json(report["receipt"])["commands"][0]["reported_warnings"], [["inspect"]])
        self.assertEqual(report, evidence.summary(self.session, self.resume()))

    def test_bad_usage_is_unknown_and_code_is_independent(self):
        self.events[-1]["usage"] = dict(input_tokens=10, cached_input_tokens=11, output_tokens=1)
        report = evidence.summary(self.session, self.start(37))
        self.assertIsNone(report["usage"])
        self.assertEqual((report["client_exit"], report["exit_code"]), (37, 1))
        self.assertFalse(report["ready_for_review"])

    def test_exit_is_durable_before_postflight_and_never_inferred(self):
        self.capture.side_effect = [self.snap, PermissionError("blocked"), self.snap]
        with self.assertRaises(PermissionError):
            self.start(37)
        receipt = self.session / "run.json"
        self.assertEqual(read_json(receipt)["exit"], 37)
        pending = read_json(self.session / "evidence.json")
        self.assertEqual(pending["postflight"], "pending")
        self.assertEqual(pending["collection_errors"], ["PermissionError"])
        self.assertEqual(pending["commands"][0]["reported_exits"], [1, 0])
        self.assertFalse(pending["ready_for_review"])
        original = receipt.read_bytes()
        with patch.object(subprocess, "run", side_effect=AssertionError("unexpected client restart")):
            result = self.resume()
            self.assertEqual(result, self.resume())
        self.assertEqual(result["client_exit"], 37)
        self.assertTrue(result["turn_completed"])
        self.assertFalse(result["ready_for_review"])
        self.assertEqual(result["exit_code"], 1)
        self.assertEqual(receipt.read_bytes(), original)
        self.assertEqual(self.capture.call_count, 3)

    def test_recovery_after_interruption_retains_status(self):
        self.capture.side_effect = [self.snap, KeyboardInterrupt(), self.snap]
        with self.assertRaises(KeyboardInterrupt):
            self.start()
        with patch.object(subprocess, "run") as client:
            result = self.resume()
        client.assert_not_called()
        self.assertTrue(result["ready_for_review"])
        self.assertEqual(result["client_exit"], 0)
        self.assertEqual(result["postflight"], "complete")

    def test_truncated_trace_stays_incomplete(self):
        self.events.pop()
        self.assertFalse(self.start()["ready_for_review"])

    def test_missing_command_exit_is_not_zero(self):
        del self.events[2]["item"]["exit_code"]
        self.assertFalse(self.start()["ready_for_review"])

    def test_malformed_event_does_not_erase_the_client_exit(self):
        self.events.insert(1, {"type": "item.completed", "item": None})
        result = self.start()
        self.assertEqual(result["client_exit"], 0)
        self.assertFalse(result["ready_for_review"])
        self.assertIn("invalid_event", (self.session / "events.jsonl").read_text())

    def test_changed_evidence_cannot_be_resumed(self):
        self.start()
        (self.session / "events.jsonl").write_text("")
        with self.assertRaisesRegex(ValueError, "Evidence changed"):
            self.resume()

    def test_no_client_in_ci_or_outside_a_trial(self):
        with patch.dict(os.environ, {"CI": "true"}):
            with self.assertRaisesRegex(ValueError, "local trials"):
                self.start()
        with self.assertRaisesRegex(ValueError, "Invalid run"):
            evidence.collect(SimpleNamespace(run="../other", case=7))
        self.assertFalse(self.session.exists())
