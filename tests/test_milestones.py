# SPDX-License-Identifier: MIT
"""Milestone evidence, ordering, and link geometry."""
from copy import deepcopy
from pathlib import Path
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import digest, read_json
from pdfcheck import check_timeline
from structure import check_milestones, check_plan

ISSUE = ROOT / "issues/000"


class Milestones(TestCase):
    def setUp(self):
        self.issue = read_json(ISSUE / "issue.json")
        self.story = next(r for r in self.issue["articles"] if r["id"] == "ecos-milestones")
        self.data = read_json(ISSUE / "milestones.json")
        self.art = [a for a in read_json(ISSUE / "credits.json")["assets"]
                    if self.story["id"] in a["used_in"]]

    def test_public_material(self):
        check_milestones(self.story, self.data, self.art)
        self.assertEqual((self.story["page"], self.story["pages"]), (12, 14))
        self.assertEqual(len({a["sha256"] for a in self.art}), 25)
        self.assertEqual(sorted(a["creator"] for a in self.art if a["creator"] != "ECOS Team"),
                         ["MaxClerkwell", "MaxClerkwell", "Outerfab"])
        self.assertEqual([e["offset"] for e in self.data["events"] if e["video"]], [7, 8])
        for asset in self.art:
            self.assertEqual(asset["release_tag"], "issue-000-assets-v1.0.5")
            self.assertEqual(digest(ROOT / asset["path"]), asset["sha256"])
            self.assertIn("/milestones/first-party/", asset["path"])

    def test_insert_rejects_inconsistent_fields(self):
        for name, value in (("page", 10), ("pages", 12), ("author", "editors"), ("toc_group", "projects")):
            issue = deepcopy(self.issue)
            next(r for r in issue["articles"] if r["id"] == self.story["id"])[name] = value
            with self.subTest(field=name), self.assertRaises(ValueError):
                check_plan(issue)

    def test_date_source_and_sticker_must_agree(self):
        for i, field, value in ((0, "date", "2025-08-31"), (4, "offset", 4),
                                (2, "source", self.data["events"][1]["source"]),
                                (0, "sticker", self.data["events"][3]["sticker"]),
                                (7, "video", self.data["events"][6]["video"]),
                                (-1, "kind", "report")):
            data = deepcopy(self.data)
            data["events"][i][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                check_milestones(self.story, data, self.art)
        self.art[0]["reference_url"] = self.art[-1]["reference_url"]
        with self.assertRaisesRegex(ValueError, "provenance"):
            check_milestones(self.story, self.data, self.art)

    def test_hitboxes_and_order(self):
        links = [dict(page=n, rect=[0, n, 1, n+1]) for n in range(13, 26)]
        pages = [None] * 11 + [dict(links=links, text="")]
        links.append(dict(url=self.data["events"][0]["source"], rect=[0.4, 13.4, 2, 15]))
        with self.assertRaisesRegex(ValueError, "Overlapping"):
            check_timeline(self.story, self.data, pages, {})
        links[1]["page"] = 13
        with self.assertRaisesRegex(ValueError, "timeline links"):
            check_timeline(self.story, self.data, pages, {})
