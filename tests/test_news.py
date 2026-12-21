# SPDX-License-Identifier: MIT
"""Check the approved news photograph, stories and placement in Issue 000."""
import sys
from pathlib import Path
from unittest import TestCase
from urllib.request import Request

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download, origin, USP_JPEG
from briefs_review import board_guides
from common import digest, read_json
from fetch_assets import AssetRedirect
from structure import check_plan


class Briefs(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.assets = read_json(ROOT / "issues/000/credits.json")["assets"]
        self.photo = next(r for r in self.assets if r["id"] == "brief-usp")

    def test_only_registered_usp_photograph(self):
        check_download("000", self.photo)
        for url in (USP_JPEG + "?b=1", USP_JPEG + ".tmp", USP_JPEG.replace("https:", "http:")):
            with self.assertRaises(ValueError):
                origin(url)
        with self.assertRaises(ValueError):
            AssetRedirect().redirect_request(Request(USP_JPEG), None, 302, "", {}, USP_JPEG)
        for wrong in (dict(id="stray"), dict(permission=""), dict(dimensions=[5, 6]),
                      dict(sha256="0"*64), dict(credit_text="Blit"), dict(size_bytes=64),
                      dict(path="issues/000/assets/briefs/web/other.jpg"),
                      dict(download_url="https://raw.githubusercontent.com/other.jpg")):
            with self.subTest(change=wrong), self.assertRaises(ValueError):
                check_download("000", self.photo | wrong)

    def test_issue_budget_and_board_targets(self):
        check_plan(self.issue)
        news = next(a for a in self.issue["articles"] if a["id"] == "briefs")
        self.assertEqual((news["page"], news["pages"]), (28, 4))
        self.assertEqual(set(board_guides(self.issue)), {152, 153})
        boards = next(a for a in self.issue["articles"] if a["id"] == "boards")
        boards["page"] += 2
        self.assertEqual(set(board_guides(self.issue)), {154, 155})

    def test_datelines_and_credits(self):
        news = [s for s in self.issue["sources"] if "briefs" in s["used_in"]]
        self.assertEqual(len(news), 13)
        self.assertTrue(all(s["date"] <= self.issue["editorial"]["news_as_of"] for s in news))
        self.assertTrue(all(s["id"].startswith("brief-") for s in news))
        art = [r for r in self.assets if "briefs" in r["used_in"] and r["path"].startswith("issues/000/assets/briefs/")
               and r["path"].endswith(".svg")]
        self.assertEqual(len(art), 8)
        for record in [self.photo, *art]:
            self.assertEqual(record["sha256"], digest(ROOT / record["path"]))
