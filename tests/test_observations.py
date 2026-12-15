# SPDX-License-Identifier: MIT
from contextlib import chdir
import json
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from metrics import collect, COUNTERS
from record_task import record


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
