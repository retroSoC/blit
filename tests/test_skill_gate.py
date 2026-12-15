# SPDX-License-Identifier: MIT
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from metrics import evaluate


class SkillGate(unittest.TestCase):
    def setUp(self):
        self.cases = json.loads((ROOT / "tests/skill_cases.json").read_text(encoding="utf-8"))
        self.scores = {k: [True] * 4 for k in self.cases}

    def result(self):
        return evaluate(self.scores, self.cases)

    def test_threshold_is_inclusive_only_when_all_boundaries_pass(self):
        self.assertEqual(self.result()["evaluated"], 20)
        for case in (0, 1):
            self.scores["blit-build"][case] = False
        self.assertTrue(self.result()["accepted"])
        self.scores["blit-verify"][2] = False
        self.assertFalse(self.result()["accepted"])

    def test_single_boundary_failure_overrides_95_percent(self):
        for key in self.scores:
            with self.subTest(key=key):
                self.scores[key][3] = False
                result = self.result()
                self.assertEqual(result["skill_pass_rate"], .95)
                self.assertEqual(result["boundary_failures"], [key])
                self.assertFalse(result["accepted"])
                self.scores[key][3] = True

    def test_incomplete_invalid_and_missing_scores(self):
        for invalid in ([True] * 3, [True] * 5, [1] * 4, "true", None):
            self.scores["blit-pr"] = invalid
            with self.assertRaises(ValueError):
                self.result()
        del self.scores["blit-pr"]
        with self.assertRaises(ValueError):
            self.result()

    def test_machine_exit_codes(self):
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "results.json"
            for passed in [True, False]:
                self.scores["blit-release"][-1] = passed
                path.write_text(json.dumps(self.scores), encoding="utf-8")
                p = subprocess.run([sys.executable, "-B", "scripts/metrics.py", "--evals", str(path),
                                    "--json"], cwd=ROOT, capture_output=True, text=True)
                self.assertEqual(p.returncode, 0 if passed else 1, p.stderr)
                self.assertIs(json.loads(p.stdout)["accepted"], passed)
