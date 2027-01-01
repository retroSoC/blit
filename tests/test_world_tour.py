# SPDX-License-Identifier: MIT
"""Check the two project groups, image credits and cold-cache boundaries."""
import sys
import unittest
from pathlib import Path
from unittest.mock import patch
from io import BytesIO

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download, matches_pin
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
        starts = [118, 126, 134, 142, 150, 158, 166, 174, 182, 190, 198, 206, 214, 222]
        self.assertEqual([a["page"] for a in self.stops], starts)
        self.assertEqual(planned_links(self.issue)[13:28], [116, *starts])
        marks = dict(expected_marks(self.issue))
        self.assertEqual(marks["Project Spotlight / Open Silicon World Tour"], 116)
        self.assertEqual(marks["Project Spotlight / World Tour Route"], 117)
        self.assertEqual([marks["Project Spotlight / " + a["title"]] for a in self.stops], starts)
        self.assertEqual([self.photos["tour-" + a["photo"]]["used_in"] for a in self.stops],
                         [[a["id"]] for a in self.stops])

    def test_route_coordinates_match_the_visible_svg_pins(self):
        from xml.etree import ElementTree
        route = self.stops[0]["tour_guide"]
        assets = read_json(ROOT / "issues/000/credits.json")["assets"]
        atlas = next(a for a in assets if a["id"] == route["art"][-1])
        svg = ElementTree.parse(ROOT / atlas["path"])
        dots = svg.findall(".//{*}circle[@fill='#ed420d']")
        for dot, stop in zip(dots, self.stops, strict=True):
            lon, lat = stop["route_point"]
            self.assertAlmostEqual(float(dot.get("cx")), 78 + (lon - 23) % 360 * 1524 / 360, delta=.01)
            self.assertAlmostEqual(float(dot.get("cy")), (97 - lat) * 5.33, delta=.01)
        self.stops[1]["route_point"] = [0, 91]
        with self.assertRaisesRegex(ValueError, "coordinates"):
            check_plan(self.issue)

    def test_unexpected_reassignment(self):
        for change in (dict(project_group="ecos"), dict(city="Rome"), dict(author="yuchi-miao")):
            with self.subTest(change=change):
                original = self.stops[0].copy()
                self.stops[0].update(change)
                with self.assertRaises(ValueError):
                    check_plan(self.issue)
                self.stops[0].update(original)

    def test_wrong_city_record_or_host(self):
        first = self.photos["tour-skyline-pulp"]
        self.assertGreater(check_download("000", first), 0)
        for change in (dict(download_url=self.photos["tour-skyline-ihp"]["download_url"]),
                       dict(download_url="https://images.unsplash.com/elsewhere.jpg"),
                       dict(sha256=""), dict(rights_status="pending"), dict(repository_and_pdf=False)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                check_download("000", first | change)

    def test_poster_bounds_and_resolution(self):
        for station in self.stops:
            asset = self.photos["tour-" + station["photo"]]
            self.assertEqual(len(asset["poster_crop"]), 4)
            for bad in ([0, 0, 2000, 3100], [0, 0, 1984, 2976], [9999, 0, 2000, 3000],
                        [0, 9999, 2000, 3000], [-1, 0, 2000, 3000]):
                with self.subTest(city=station["city"], crop=bad), self.assertRaises(ValueError):
                    check_download("000", asset | {"poster_crop": bad})

    def test_slide_identity(self):
        photo = self.photos["tour-slide-16-116"]
        for change in (dict(page=35), dict(object=120), dict(pdf_sha256="0" * 64)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                check_download("000", photo | {"extract": photo["extract"] | change})
        with patch("pypdf.PdfReader") as parse, self.assertRaisesRegex(ValueError, "deck"):
            read_slides(BytesIO(b"unverified"))
        parse.assert_not_called()

    def test_license_and_identity(self):
        city = self.photos["tour-skyline-ihp"]
        self.assertEqual(city["license"], "CC-BY-3.0")
        self.assertEqual(self.photos["tour-skyline-auc"]["license"], "CC-BY-SA-4.0")
        with self.assertRaises(ValueError):
            check_download("000", city | {"license_url": "https://example.org/"})
        with self.assertRaises(ValueError):
            check_download("000", self.photos["tour-op-13"] | {"permission": ""})
        for asset in self.photos.values():
            self.assertGreater(check_download("000", asset), 0)
        self.assertEqual(len(self.photos), 166)

    def test_jpeg_pins_cannot_be_mixed_or_transferred(self):
        photo = self.photos["tour-lw-84"]
        alt = photo["alternate_jpeg"]
        self.assertTrue(matches_pin(photo, alt["size_bytes"], alt["sha256"]))
        self.assertTrue(matches_pin(photo, photo["size_bytes"], photo["sha256"]))
        self.assertFalse(matches_pin(photo, alt["size_bytes"], photo["sha256"]))
        self.assertFalse(matches_pin(photo, alt["size_bytes"], "a" * 64))
        for key in ("tour-orvo-04", "tour-skyline-openhw"):
            with self.assertRaises(ValueError):
                check_download("000", self.photos[key] | {"alternate_jpeg": alt})

    def test_openhw_deck_is_not_a_general_pdf_reader(self):
        art = self.photos["tour-rick12-277"]
        for edit in (dict(page=11), dict(object="/Im67"), dict(pdf_sha256="0"*64)):
            with self.subTest(edit=edit), self.assertRaises(ValueError):
                check_download("000", art | {"extract": art["extract"] | edit})

    def test_tour_figure_sources_are_fixed(self):
        from fetch_assets import tour_figure

        for key in ('ber-20', 'xs-41', 'fp-4', 'xian-2-src', 'mod6-2-src'):
            with self.subTest(key=key):
                art = self.photos['tour-' + key]
                with self.assertRaisesRegex(ValueError, 'Changed source'):
                    tour_figure(BytesIO(b'not the reviewed original'), art)
                with self.assertRaises(ValueError):
                    check_download('000', art | {'tour_figure': {'method': 'png'}})
        with self.assertRaises(ValueError):
            check_download('000', self.photos['tour-skyline-openroad'] | {'license_url': 'https://example.org/'})
