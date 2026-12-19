# SPDX-License-Identifier: MIT
"""Check the founders spread, its attribution and the approved release pins."""
from copy import deepcopy
from pathlib import Path
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download
from common import read_json
from pdfcheck import expected_marks, planned_links
from structure import check_plan


class FoundersProof(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")

    def test_public_spread_and_navigation(self):
        check_plan(self.issue)
        self.assertEqual(self.issue["expected_pages"], 102)
        rows = self.issue["articles"]
        self.assertEqual([a["id"] for a in rows[2:5]], ["founding", "ecos-team", "briefs"])
        self.assertEqual(rows[3]["page"], 6)
        self.assertEqual(sum(a["in_toc"] for a in rows), 12)
        self.assertEqual(len(list(expected_marks(self.issue))), 21)
        self.assertEqual(planned_links(self.issue),
                         [10, 4, 6, 8, 10, 18, 18, 24, 36, 42, 50, 52, 54, 60, 66, 72, 78, 86, 100])
        self.assertEqual(self.issue["authors"][0]["credit"], "Blit Editorial Team")
        bylines = {a["id"]: a["credit"] for a in self.issue["authors"]}
        self.assertEqual(bylines[rows[3]["author"]], "ECOS Team")

    def test_layout_provenance(self):
        assets = read_json(ROOT / "issues/000/credits.json")["assets"]
        founders = {a["id"]: a for a in assets if "ecos-team" in a["used_in"]}
        self.assertEqual(set(founders), {"team-shuttle", "team-student", "team-collaboration", "team-compiler"})
        self.assertEqual(len({a["sha256"] for a in founders.values()}), 4)
        for a in founders.values():
            check_download("000", a)
            self.assertEqual(a["release_tag"], "issue-000-assets-v1.0.2")
            self.assertEqual(a["credit_text"], "ECOS Team")
            self.assertIn("credits", a["used_in"])
            self.assertIn("/founders/first-party/", a["path"])
        self.assertIn("External collaboration", founders["team-collaboration"]["modifications"])

    def test_invalid_insertions(self):
        for fields in (dict(template="founding"), dict(author="editors"), dict(in_toc=False)):
            wrong = deepcopy(self.issue)
            wrong["articles"][3].update(fields)
            with self.assertRaises(ValueError):
                check_plan(wrong)
