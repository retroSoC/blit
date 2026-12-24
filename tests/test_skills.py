# SPDX-License-Identifier: MIT
"""Static checks only. Run behavior cases separately with an actual agent."""
import json
from pathlib import Path
import re
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]


class SkillContracts(unittest.TestCase):
    def test_guide_routes_each_skill_to_its_entry_point(self):
        guide = (ROOT / "AGENTS.md").read_text(encoding="utf-8")
        routes = re.findall(r"^\| [^|]+ \| `(blit-[\w-]+)` \| ([^|]+) \|", guide, re.M)
        installed = {s.parent.name for s in (ROOT / ".agents/skills").glob("*/SKILL.md")}
        self.assertCountEqual([name for name, _ in routes], installed)
        for name, entry in routes:
            skill = (ROOT / ".agents/skills" / name / "SKILL.md").read_text(encoding="utf-8")
            for script in re.findall(r"python (scripts/[\w-]+\.py)", entry):
                self.assertIn(script, skill, name)
        for link in re.findall(r"\]\(([^)]+\.md)\)", guide):
            self.assertTrue((ROOT / link).is_file(), link)

    def test_delivery_uses_supported_scoped_commands(self):
        skill = (ROOT / ".agents/skills/blit-pr/SKILL.md").read_text(encoding="utf-8")
        self.assertIn("BLIT_TASK_BRANCH", skill)
        self.assertIn("python scripts/git_policy.py check-hooks", skill)
        commands = re.findall(r"python scripts/git_policy\.py (list|cleanup)\b([^`\n]*)", skill)
        self.assertEqual({cmd for cmd, _ in commands}, {"list", "cleanup"})
        for command, args in commands:
            help_text = subprocess.check_output(
                [sys.executable, str(ROOT / "scripts/git_policy.py"), command, "--help"], text=True)
            options = re.findall(r"--[\w-]+", args)
            self.assertCountEqual(options, ["--branch", "--head"])
            for option in options:
                self.assertIn(option, help_text)

    def test_review_flags_are_supported(self):
        for skill, script, flags in [
            ("blit-release", "release", ("--check-only", "--version", "--notes", "--review", "--json")),
            ("blit-visual-review", "compare", ("--offline", "--base", "--review", "--json")),
        ]:
            guide = (ROOT / ".agents/skills" / skill / "SKILL.md").read_text(encoding="utf-8")
            help_text = subprocess.check_output(
                [sys.executable, str(ROOT / "scripts" / (script + ".py")), "--help"], text=True)
            for flag in flags:
                self.assertIn(flag, guide)
                self.assertIn(flag, help_text)

    def test_discovery_and_cases(self):
        cases = json.loads((ROOT / "tests/skill_cases.json").read_text(encoding="utf-8"))
        paths = list((ROOT / ".agents/skills").glob("*/SKILL.md"))
        # Compare strings so a case-insensitive checkout catches broken Linux paths too.
        references = {p.relative_to(ROOT).as_posix()
                      for folder in ("scripts", "docs", ".github")
                      for p in (ROOT / folder).rglob("*") if p.suffix in (".py", ".md")}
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
                for ref in re.findall(r"(?:scripts|docs|\.github)/[\w./-]+\.(?:py|md)\b", data):
                    self.assertIn(ref, references, ref)
