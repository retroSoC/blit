# SPDX-License-Identifier: MIT
"""Static checks only. Run behavior cases separately with an actual agent."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]


class SkillContracts(unittest.TestCase):
    def test_discovery_and_cases(self):
        cases = json.loads((ROOT / "tests/skill_cases.json").read_text(encoding="utf-8"))
        paths = list((ROOT / ".agents/skills").glob("*/SKILL.md"))
        self.assertEqual({s.parent.name for s in paths}, set(cases))
        self.assertTrue(paths)
        for path in paths:
            name = path.parent.name
            with self.subTest(skill=name):
                data = path.read_text(encoding="utf-8")
                header = re.match(r"^---\nname: ([a-z0-9-]+)\ndescription: ([^\n]+)\n---\n", data)
                self.assertIsNotNone(header)
                self.assertEqual(header[1], name)
                self.assertTrue(0 < len(header[2]) <= 1024)
                self.assertEqual(len(cases[name]), 4)
                self.assertIn(name, cases[name][0][0])
                self.assertNotIn(name, cases[name][1][0])
                for prompt, result in cases[name]:
                    self.assertTrue(prompt.strip() and result.strip())
                for command in re.findall(r"python (scripts/[\w-]+\.py)", data):
                    self.assertTrue((ROOT / command).is_file(), command)
