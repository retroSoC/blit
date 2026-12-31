# SPDX-License-Identifier: MIT
"""Exercise the Studio story, publication records and adjacent articles."""
from copy import deepcopy
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download
from common import read_json, digest
from structure import check_plan, check_studio_art
from pdfcheck import check_studio, planned_links, expected_marks


class StudioEdition(unittest.TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.rows = {e["id"]: e for e in self.issue["articles"]}
        photos = read_json(ROOT / "issues/000/credits.json")["assets"]
        self.art = [a for a in photos if "studio" in a["used_in"]]

    def test_spread_order(self):
        check_plan(self.issue)
        self.assertEqual(self.issue["expected_pages"], 317)
        projects = [a["page"] for a in self.rows.values() if a.get("toc_group") == "projects"]
        self.assertEqual(projects, [44, 56, 62, 72, 74, 110, 118, 126, 134, 142, 150, 158, 166, 174, 182, 190, 198, 206, 214, 222])
        self.assertEqual(self.rows["studio"]["pages"], 6)
        self.assertEqual(len(list(expected_marks(self.issue))), 72)
        self.assertEqual(dict(expected_marks(self.issue))["Project Spotlight / ECOS Studio"], 56)
        self.assertEqual(planned_links(self.issue).count(56), 1)
        self.rows["studio"]["page"] += 2
        with self.assertRaises(ValueError):
            check_plan(self.issue)

    def test_original_screens_and_video(self):
        check_studio_art(self.art)
        self.assertEqual(len(self.art), 12)
        for a in self.art:
            check_download("000", a)
            self.assertEqual(digest(ROOT / a["path"]), a["sha256"])
            self.assertGreaterEqual(a["dimensions"][0] * 25.4 / a["print_mm"], 300)
            if a["capture_kind"] == "video":
                self.assertEqual(a["dimensions"], [960, 544])
                self.assertNotIn("crop_xywh", a)
                self.assertNotIn("original_sha256", a)

    def test_invalid_capture(self):
        for key, bad in [("route", dict(time="02:01")), ("place", dict(crop_xywh=[0, 0, 960, 544])),
                         ("hub", dict(offset=0)), ("bench", dict(crop_xywh=[0, 30, 1440, 930])),
                         ("timing", dict(print_mm=125)), ("viewer", dict(reference_url=""))]:
            with self.subTest(key=key), self.assertRaises(ValueError):
                art = deepcopy(self.art)
                next(a for a in art if a["id"] == "studio-" + key).update(bad)
                check_studio_art(art)

    def test_handoffs_and_source_links(self):
        pages = [dict(text="ECOS Team", links=[]) for _ in range(317)]
        pages[1]["links"] = [dict(page=56)]
        pages[55]["text"] += " By Blit Editorial Team"
        pages[60]["text"] += " 02:01 02:07 02:11"
        for n in range(56, 61):
            pages[n]["links"].append(dict(page=56))
        pages[55]["links"] = [dict(page=n) for n in (57, 58, 59, 60)]
        pages[60]["links"].append(dict(page=62))
        for a in self.art:
            pages[55 + a["offset"]]["links"].extend(
                [dict(url=a["source_url"]), dict(url=a["reference_url"])])
        check_studio(self.issue, self.rows, pages)
        for page, index in [(1, 0), (55, 0), (60, 1), (58, -1), (57, 0), (55, -2)]:
            with self.subTest(page=page, index=index), self.assertRaises(ValueError):
                missing = deepcopy(pages)
                del missing[page]["links"][index]
                check_studio(self.issue, self.rows, missing)
