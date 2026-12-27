# SPDX-License-Identifier: MIT
"""Check the two project groups, image credits and cold-cache boundaries."""
import sys
import unittest
from pathlib import Path
from unittest.mock import patch
from io import BytesIO

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download
from common import read_json
from fetch_assets import read_slides
from pdfcheck import expected_marks, planned_links
from structure import check_plan


class Tour(unittest.TestCase):
    def setUp(self):
        folder = ROOT / "issues/000"
        self.issue = read_json(folder / "issue.json")
        self.stops = [r for r in self.issue["articles"] if r.get("project_group") == "external"]
        self.photos = {a["id"]: a for a in read_json(folder / "credits.json")["assets"]
                       if a["id"].startswith("tour-")}

    def test_navigation(self):
        check_plan(self.issue)
        starts = [116, 124, 132, 140]
        self.assertEqual([a["page"] for a in self.stops], starts)
        self.assertEqual(planned_links(self.issue)[20:24], starts)
        marks = dict(expected_marks(self.issue))
        self.assertEqual([marks["Project Spotlight / " + a["title"]] for a in self.stops], starts)
        self.assertEqual([self.photos["tour-" + a["photo"]]["used_in"] for a in self.stops],
                         [["contents", a["id"]] for a in self.stops])

    def test_unexpected_reassignment(self):
        for change in (dict(project_group="ecos"), dict(city="Rome"), dict(author="yuchi-miao")):
            with self.subTest(change=change):
                original = self.stops[0].copy()
                self.stops[0].update(change)
                with self.assertRaises(ValueError):
                    check_plan(self.issue)
                self.stops[0].update(original)

    def test_wrong_city_record_or_host(self):
        first = self.photos["tour-gf1-i"]
        self.assertGreater(check_download("000", first), 0)
        for change in (dict(download_url=self.photos["tour-gf17-i"]["download_url"]),
                       dict(download_url="https://www.goodfreephotos.com/elsewhere.jpg"),
                       dict(sha256=""), dict(rights_status="pending"), dict(repository_and_pdf=False)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                check_download("000", first | change)

    def test_slide_identity(self):
        photo = self.photos["tour-slide-16-116"]
        for change in (dict(page=35), dict(object=120), dict(pdf_sha256="0" * 64)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                check_download("000", photo | {"extract": photo["extract"] | change})
        with patch("pypdf.PdfReader") as parse, self.assertRaisesRegex(ValueError, "deck"):
            read_slides(BytesIO(b"unverified"))
        parse.assert_not_called()
