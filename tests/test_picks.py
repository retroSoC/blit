# SPDX-License-Identifier: MIT
"""Exercise the annual edition, photo reconstruction and physical opener scale."""
from contextlib import chdir
from copy import deepcopy
from math import atan2, degrees, dist
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download, photo_windows
from common import digest, read_json, write_json
from fetch_assets import fetch
from structure import check_plan


class AnnualPicks(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.assets = {a["id"]: a for a in read_json(ROOT / "issues/000/credits.json")["assets"]}

    def test_board_allocations_and_evidence(self):
        check_plan(self.issue)
        cards = self.issue["articles"][-4]["chapters"]
        self.assertEqual([c["offset"] for c in cards], [0, 2, 3, 4, 6, 8, 9, 10, 11, 12])
        self.assertEqual([c["key"] for c in cards if c["pages"] == 2], ["lpi", "k3", "duo", "mosaico"])
        self.assertEqual(cards[1]["chip"], "JH7110S")
        for field, change in [("key", cards[0]["key"]), ("offset", 3), ("community", "")]:
            broken = deepcopy(self.issue)
            broken["articles"][-4]["chapters"][1][field] = change
            with self.assertRaises(ValueError):
                check_plan(broken)

    def test_closing_project_and_profile_order(self):
        for change in (dict(chip="ESP32-P4"), dict(key="other"), dict(pages=1)):
            broken = deepcopy(self.issue)
            broken["articles"][-4]["chapters"][-1].update(change)
            with self.assertRaisesRegex(ValueError, "ESP-Mosaico"):
                check_plan(broken)
        self.issue["articles"][-8]["profiles"].reverse()
        with self.assertRaisesRegex(ValueError, "processor profiles"):
            check_plan(self.issue)

    def test_previous_nine_board_guide(self):
        # The comparison tool applies the current validator to the 122-page base.
        rows = self.issue["articles"]
        from tour_fixture import before_tour
        before_tour(self.issue)
        check_plan(self.issue)
        # Reconstruct the 201-page edition before removing its six project stories.
        first = next(row for row in rows if "project_guide" in row)
        pages = first.pop("project_guide")["pages"]
        for row in rows[rows.index(first):]:
            row["page"] -= pages
            row.pop("project_group", None)
        self.issue["expected_pages"] -= pages
        self.assertEqual(self.issue["expected_pages"], 201)
        check_plan(self.issue)
        # Restore the approved 173-page plan before ECC.
        factory = next(r for r in rows if r["id"] == "factory")
        for row in rows[rows.index(factory) + 1:]:
            row["page"] -= factory["pages"]
        rows.remove(factory)
        self.issue["expected_pages"] -= factory["pages"]
        self.assertEqual(self.issue["expected_pages"], 191)
        check_plan(self.issue)
        studio = next(r for r in rows if r["id"] == "studio")
        for row in rows[rows.index(studio)+1:]:
            row["page"] -= studio["pages"]
        rows.remove(studio)
        self.issue["expected_pages"] -= studio["pages"]
        self.assertEqual(self.issue["expected_pages"], 185)
        check_plan(self.issue)
        ecc = next(r for r in rows if r["id"] == "ecc")
        for row in rows[rows.index(ecc)+1:]:
            row["page"] -= ecc["pages"]
        rows.remove(ecc)
        self.issue["expected_pages"] -= ecc["pages"]
        self.assertEqual(self.issue["expected_pages"], 173)
        check_plan(self.issue)
        # Remove the third spotlight before testing the 167-page predecessor.
        osoc = next(r for r in rows if r["id"] == "osoc")
        for row in rows[rows.index(osoc)+1:]:
            row["page"] -= osoc["pages"]
        rows.remove(osoc)
        self.issue["expected_pages"] -= osoc["pages"]
        self.assertEqual(self.issue["expected_pages"], 167)
        check_plan(self.issue)
        # Rebuild the single-article, 162-page predecessor.
        series = next(a for a in rows if a["id"] == "physical-design")
        lesson = rows[rows.index(series)+1]
        plate = lesson.pop("prelude")
        for row in rows[rows.index(lesson):]:
            row["page"] -= plate["pages"]
        self.issue["expected_pages"] -= plate["pages"]
        self.assertEqual(self.issue["expected_pages"], 166)
        check_plan(self.issue)
        lesson["opener"] = series["opener"]
        lesson.pop("toc_group")
        for row in rows[rows.index(series)+1:]:
            row["page"] -= series["pages"]
        rows.remove(series)
        self.issue["expected_pages"] -= series["pages"]
        self.assertEqual(self.issue["expected_pages"], 162)
        check_plan(self.issue)
        # Keep the 148-page edition comparable before undoing earlier inserts.
        history = next(a for a in rows if a["id"] == "ecos-milestones")
        next(a for a in rows if a["id"] == "ecos-team").pop("toc_group")
        for row in rows[rows.index(history)+1:]:
            row["page"] -= history["pages"]
        rows.remove(history)
        self.issue["expected_pages"] -= history["pages"]
        self.assertEqual(self.issue["expected_pages"], 148)
        check_plan(self.issue)
        # Reconstruct and check the last guide before the eight opening pairs.
        shift = 0
        for row in rows:
            shift += row.pop("opener", {}).get("pages", 0)
            row["page"] -= shift
        self.issue["expected_pages"] -= shift
        self.assertEqual(self.issue["expected_pages"], 132)
        check_plan(self.issue)
        # Undo the PDK insert and expanded news before the nine-board predecessor.
        kit = next(a for a in rows if a["id"] == "ics55")
        for a in rows[rows.index(kit)+1:]:
            a["page"] -= kit["pages"]
        rows.remove(kit)
        r1 = next(a for a in rows if a["id"] == "retrosoc")
        r1.pop("toc_group")
        r1["section"] = "Product Spotlight"
        briefs = next(a for a in rows if a["id"] == "briefs")
        briefs["pages"] -= 2
        for a in rows[rows.index(briefs)+1:]:
            a["page"] -= 2
        rows[-8].pop("profiles")
        self.assertEqual(rows.pop(-5)["id"], "espressif")
        boards = rows[-4]
        boards["pages"] -= boards["chapters"].pop()["pages"]
        start = boards["page"] - 4
        for row in rows[-4:]:
            row["page"] = start
            start += row["pages"]
        self.issue["expected_pages"] = start - 1
        self.assertEqual(self.issue["expected_pages"], 122)
        check_plan(self.issue)

    def test_opener_calibration(self):
        placed = {}
        for asset in self.assets.values():
            for key, view in asset.get("views", {}).items():
                if "geometry" not in view:
                    continue
                geom, body = view["geometry"], view["calibration"]
                a, b = body["axis"]
                pitch = geom["width"] / view["box"][2]
                self.assertAlmostEqual(dist(a, b) * pitch / body["size"][0], 1.10, places=5)
                direction = degrees(atan2(b[1] - a[1], b[0] - a[0])) + geom["angle"]
                self.assertAlmostEqual(direction, body["rotation"], places=5)
                self.assertEqual(body["rotation"] % 90, 0)
                self.assertGreaterEqual(25.4 * asset["dimensions"][0] / view["basis"] / pitch, 300)
                placed[key] = body["rotation"] % 180
        self.assertEqual(placed, dict(lite=90, duo=0, thing=0, pico=0, pro=0, rp=0))

    def test_restore_only_from_checked_original(self):
        record = self.assets["pick-pro"]
        with TemporaryDirectory() as tmp, chdir(tmp), patch("fetch_assets.download") as network:
            Path("issues/000").mkdir(parents=True)
            write_json("issues/000/credits.json", {"assets": [record]})
            fetch("000", offline=True, cache=ROOT)
            path, view = next(photo_windows(record))
            self.assertEqual(digest(path), view["sha256"])
            path.unlink()
            with self.assertRaisesRegex(ValueError, "Missing photographic window"):
                fetch("000", check=True)
            self.assertFalse(path.exists())
            fetch("000", offline=True)
            self.assertEqual(digest(path), view["sha256"])
            path.write_bytes(b"Keep the damaged file")
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                fetch("000")
            self.assertEqual(path.read_bytes(), b"Keep the damaged file")
            network.assert_not_called()

    def test_window_input_boundaries(self):
        record = self.assets["pick-thing"]
        window = record["views"]["thing"]
        for name, view in [("../outside", window), ("thing", window | {"box": [1, 2, -3, 4]}),
                           ("thing", window | {"outline": 'M0 0"/><image href="external"'}),
                           ("thing", window | {"sha256": ""})]:
            with self.assertRaises(ValueError):
                check_download("000", record | {"views": {name: view}})
