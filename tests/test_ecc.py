# SPDX-License-Identifier: MIT
"""Check ECC provenance, run data and compatibility with the preceding proof."""
from copy import deepcopy
from pathlib import Path
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import read_json
from pdfcheck import expected_marks, planned_links
from structure import check_ecc, check_plan


class CompilerFeature(TestCase):
    def setUp(self):
        folder = ROOT / "issues/000"
        self.issue = read_json(folder / "issue.json")
        self.assets = read_json(folder / "credits.json")["assets"]
        self.data = read_json(folder / "ecc-data.json")

    def test_layout_and_earlier_edition(self):
        check_plan(self.issue)
        marks = dict(expected_marks(self.issue))
        self.assertEqual([marks["ECC / From RTL to GDS"], marks["ECC / Inside the Compiler"]], [44, 50])
        stories = self.issue["articles"]
        from tour_fixture import before_tour
        before_tour(self.issue)
        check_plan(self.issue)
        # Drop the group opening before checking the earlier editions.
        entry = next(r for r in stories if r["id"] == "ecc")
        pages = entry.pop("project_guide")["pages"]
        for r in stories[stories.index(entry):]:
            r["page"] -= pages
            r.pop("project_group", None)
        self.issue["expected_pages"] -= pages
        self.assertEqual(self.issue["expected_pages"], 201)
        check_plan(self.issue)
        factory = next(r for r in stories if r["id"] == "factory")
        for row in stories[stories.index(factory) + 1:]:
            row["page"] -= factory["pages"]
        stories.remove(factory)
        self.issue["expected_pages"] -= factory["pages"]
        self.assertEqual(self.issue["expected_pages"], 191)
        check_plan(self.issue)
        studio = next(r for r in stories if r["id"] == "studio")
        for row in stories[stories.index(studio)+1:]:
            row["page"] -= studio["pages"]
        stories.remove(studio)
        self.issue["expected_pages"] -= studio["pages"]
        self.assertEqual(self.issue["expected_pages"], 185)
        check_plan(self.issue)
        ecc = next(a for a in stories if a["id"] == "ecc")
        for row in stories[stories.index(ecc)+1:]:
            row["page"] -= ecc["pages"]
        stories.remove(ecc)
        self.issue["expected_pages"] -= ecc["pages"]
        check_plan(self.issue)
        self.assertEqual(self.issue["expected_pages"], 173)
        self.assertEqual(planned_links(self.issue)[7:16], [42, 44, 80, 44, 50, 62, 68, 76, 78])

    def test_release_and_shuttle(self):
        check_ecc(self.data, self.assets)
        plots = [a for a in self.assets if a["id"].startswith("run-")]
        self.assertEqual(len(plots), 6)
        for art in plots:
            self.assertEqual(art["release_tag"], "issue-000-assets-v1.0.9")
            self.assertEqual(art["used_in"], ["ecc"])
        plots[0]["offset"] += 1
        with self.assertRaises(ValueError):
            check_ecc(self.data, self.assets)

    def test_samples_and_step_order(self):
        bad = deepcopy(self.data)
        bad["samples"][-2]["resp_rdy"] = 1
        with self.assertRaisesRegex(ValueError, "handshakes"):
            check_ecc(bad, self.assets)
        self.data["steps"].reverse()
        with self.assertRaisesRegex(ValueError, "21-step"):
            check_ecc(self.data, self.assets)
