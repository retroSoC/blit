# SPDX-License-Identifier: MIT
"""Check section budgets, independent bookmarks, repeated titles and body links."""
from copy import deepcopy
from pathlib import Path
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import read_json
from pdfcheck import article_starts, expected_marks, planned_links
from structure import check_plan


class Openings(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.rows = self.issue["articles"]
        self.openings = [r for r in self.rows if "opener" in r]

    def test_only_the_eight_departments(self):
        check_plan(self.issue)
        self.assertEqual([a["id"] for a in self.openings],
                         ["briefs", "layout", "physical-design", "tools", "agent-harness",
                          "blink", "hardware", "community"])
        starts = [r["page"] - r["opener"]["pages"] for r in self.openings]
        self.assertEqual(starts, [26, 32, 114, 127, 135, 143, 151, 161])
        links = planned_links(self.issue)
        self.assertFalse(set(starts).intersection(links))
        marks = dict(expected_marks(self.issue))
        for row, start in zip(self.openings, starts):
            self.assertEqual(marks[row["section"] + " / Section opener"], start)
            self.assertIn(row["page"], links)

    def test_reject_broken_pairs(self):
        for change in (dict(note="Short"), dict(note="word " * 51), dict(pages=1),
                       dict(art=[]), dict(file=self.openings[-1]["opener"]["file"])):
            broken = deepcopy(self.issue)
            next(a for a in broken["articles"] if a["id"] == "briefs")["opener"].update(change)
            with self.subTest(fields=change), self.assertRaises(ValueError):
                check_plan(broken)

    def test_poster_cannot_hide_a_missing_body(self):
        texts = [""] * self.issue["expected_pages"]
        for row in self.openings:
            texts[row["page"] - 3] = row["title"]
        starts = article_starts(self.issue, texts)
        for row in self.openings:
            self.assertIsNone(starts[self.rows.index(row) - 2])
