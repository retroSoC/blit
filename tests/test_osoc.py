# SPDX-License-Identifier: MIT
"""Check Project Spotlight navigation, the course and the pinned OSOC images."""
import sys
from pathlib import Path
from unittest import TestCase
from copy import deepcopy

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import digest, read_json
from asset_records import check_download
from pdfcheck import expected_marks, planned_links
from structure import check_plan, check_osoc


class StudentFeature(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.rows = self.issue["articles"]
        self.story = next(r for r in self.rows if r["id"] == "osoc")

    def test_added_project_and_legacy_navigation(self):
        check_plan(self.issue)
        self.assertEqual(self.story["author"], "editors")
        self.assertEqual(dict(expected_marks(self.issue))["Project Spotlight / One Student One Chip"], 110)
        self.assertEqual(planned_links(self.issue)[7:20], [42, 44, 56, 62, 72, 74, 110, 74, 80, 92, 98, 106, 108])
        from tour_fixture import before_tour
        before_tour(self.issue)
        check_plan(self.issue)
        self.rows.remove(self.story)
        self.issue["expected_pages"] -= self.story["pages"]
        for other in self.rows:
            if other["page"] > self.story["page"]:
                other["page"] -= self.story["pages"]
        check_plan(self.issue)
        self.assertEqual(planned_links(self.issue)[7:19], [42, 44, 56, 62, 72, 74, 74, 80, 92, 98, 106, 108])

    def test_seven_stages_have_real_entries(self):
        data = read_json(ROOT / "issues/000/osoc.json")
        self.assertEqual(data["version"], "v26.07")
        self.assertEqual("".join(s["stage"] for s in data["stages"]), "FEDCBAS")
        urls = {s["id"]: s["url"] for s in self.issue["sources"] if "osoc" in s["used_in"]}
        for stop in data["stages"]:
            self.assertTrue(urls["osoc-" + stop["entry"]].startswith("https://ysyx.oscc.cc/docs/en/"))
        self.assertEqual([s["entry"] for s in data["stages"][-2:]], ["study", "study"])

    def test_publication_copies(self):
        assets = read_json(ROOT / "issues/000/credits.json")["assets"]
        photos = [a for a in assets if "osoc" in a["used_in"]]
        self.assertEqual(len(photos), 6)
        for item in photos:
            check_download("000", item)
            self.assertEqual(item["release_tag"], "issue-000-assets-v1.0.8")
            self.assertEqual(digest(ROOT / item["path"]), item["sha256"])
        course = read_json(ROOT / "issues/000/osoc.json")
        sources = {s["id"] for s in self.issue["sources"]}
        check_osoc(course, sources, photos)
        for key, value in (("offset", 4), ("reference_url", "https://example.org/"),
                           ("original_sha256", "missing"), ("used_in", ["osoc"])):
            bad = deepcopy(photos)
            bad[0][key] = value
            with self.subTest(field=key), self.assertRaises(ValueError):
                check_osoc(course, sources, bad)

    def test_incomplete_route(self):
        course = read_json(ROOT / "issues/000/osoc.json")
        course["stages"].pop()
        with self.assertRaisesRegex(ValueError, "v26.07"):
            check_osoc(course, {s["id"] for s in self.issue["sources"]}, [])
