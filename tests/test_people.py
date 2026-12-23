# SPDX-License-Identifier: MIT
"""Check the two-page roster and its separation from bylines and publication."""
from contextlib import chdir
from copy import deepcopy
from pathlib import Path
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch
from urllib.request import Request
from xml.etree import ElementTree
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import EDITOR_PHOTO, check_download
from common import digest, read_json, write_json
from fetch_assets import AssetRedirect, fetch
from structure import check_people, check_plan


class Directory(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.roster = read_json(ROOT / "issues/000/people.json")
        self.credits = read_json(ROOT / "issues/000/credits.json")
        self.assets = {a["id"]: a for a in self.credits["assets"] if "people" in a["used_in"]}

    def test_previous_order_still_valid(self):
        original = self.issue["expected_pages"]
        rows = self.issue["articles"]
        entry = rows.pop(3)
        self.assertEqual(entry["id"], "people")
        for row in rows[3:]:
            row["page"] -= entry["pages"]
        self.issue["expected_pages"] -= entry["pages"]
        check_plan(self.issue)
        self.assertEqual(entry["pages"], 2)
        self.assertEqual(self.issue["expected_pages"], original - 2)

    def test_roster_and_order(self):
        check_people(self.roster, self.issue, self.credits)
        check_plan(self.issue)
        self.assertEqual([r["page"] for r in self.issue["articles"][2:7]], [4, 6, 8, 12, 28])
        staff = self.roster["editors"]
        self.assertEqual([p["name"] for p in staff], ["Hao Li", "Yuyang Miao", "Yuchi Miao"])
        self.assertEqual([p["avatar_type"] for p in staff], ["initials", "initials", "github"])
        self.assertEqual(len(self.roster["contributors"]), 10)
        self.issue["articles"][3]["chapters"][1]["offset"] = 2
        with self.assertRaisesRegex(ValueError, "directory pages"):
            check_plan(self.issue)

    def test_personal_bylines(self):
        check_people(self.roster, self.issue, self.credits)
        self.assertTrue(all(p["publication_consent"] == "proof-only" for p in self.roster["editors"]))
        assignments = {
            "yuchi-miao": ["layout", "retrosoc", "physical-design", "classroom", "tools", "agent-harness", "blink"],
            "yuyang-miao": ["ics55"],
            "hao-li": ["hardware", "community"],
        }
        for editor in self.roster["editors"]:
            stories = assignments[editor["id"]]
            signed = [a["id"] for a in self.issue["articles"] if a["author"] == editor["id"]]
            self.assertEqual(signed, stories)
            self.assertEqual([editor["bylines"][s]["format"] for s in signed],
                             ["full"] + ["short"] * (len(signed)-1))
        for writer in ("editors", "hao-li", self.roster["contributors"][0]["id"]):
            wrong = deepcopy(self.issue)
            next(row for row in wrong["articles"] if row["id"] == "layout")["author"] = writer
            with self.subTest(writer=writer), self.assertRaises(ValueError):
                check_people(self.roster, wrong, self.credits)

    def test_author_consent_and_source_scope(self):
        for change in (dict(initials="HL"), dict(github="https://github.com/example")):
            wrong = deepcopy(self.roster)
            wrong["editors"][1].update(change)
            with self.assertRaisesRegex(ValueError, "initials"):
                check_people(wrong, self.issue, self.credits)
        frozen = deepcopy(self.issue)
        frozen["editorial"]["stage"] = "frozen"
        staff = deepcopy(self.roster)
        for editor in staff["editors"]:
            editor["publication_consent"] = "confirmed"
        with self.assertRaisesRegex(ValueError, "Confirm initials"):
            check_people(staff, frozen, self.credits)
        self.assets["editor-yuchi"]["used_in"].remove("tools")
        with self.assertRaisesRegex(ValueError, "portrait use"):
            check_people(self.roster, self.issue, self.credits)

    def test_samples_stay_fictional(self):
        for patch_data in [dict(github="https://github.com/example"), dict(pull_request="test"),
                           dict(placeholder=False), dict(id="editors"), dict(avatar="editor-yuchi")]:
            roster = deepcopy(self.roster)
            roster["contributors"][0].update(patch_data)
            with self.assertRaises(ValueError):
                check_people(roster, self.issue, self.credits)
        self.issue["editorial"]["stage"] = "frozen"
        with self.assertRaisesRegex(ValueError, "placeholders"):
            check_people(self.roster, self.issue, self.credits)

    def test_original_pixel_portraits(self):
        hashes = set()
        for sample in self.roster["contributors"]:
            self.assertTrue(sample["placeholder"])
            record = self.assets[sample["avatar"]]
            svg = ElementTree.parse(ROOT / record["path"]).getroot()
            self.assertEqual(svg.get("viewBox"), "0 0 32 32")
            self.assertTrue(all(e.tag.split("}")[-1] in ("svg", "rect", "title", "path") for e in svg.iter()))
            self.assertEqual(record["sha256"], digest(ROOT / record["path"]))
            hashes.add(record["sha256"])
        self.assertEqual(len(hashes), 10)

    def test_portrait_pin_and_bad_sources(self):
        photo = self.assets["editor-yuchi"]
        check_download("000", photo)
        for change in [dict(download_url=EDITOR_PHOTO.replace("13957314", "1")),
                       dict(download_url=EDITOR_PHOTO + "&size=100"), dict(id="other"),
                       dict(source_url="https://github.com/example"), dict(permission="")]:
            with self.assertRaises(ValueError):
                check_download("000", photo | change)
        with self.assertRaises(ValueError):
            AssetRedirect().redirect_request(Request(EDITOR_PHOTO), None, 302, "", {}, EDITOR_PHOTO)
        with TemporaryDirectory() as tmp, chdir(tmp), patch("fetch_assets.download") as network:
            Path("issues/000").mkdir(parents=True)
            write_json("issues/000/credits.json", {"assets": [photo]})
            fetch("000", offline=True, cache=ROOT)
            path = Path(photo["path"])
            self.assertEqual(digest(path), photo["sha256"])
            path.write_bytes(b"changed portrait")
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                fetch("000")
            self.assertEqual(path.read_bytes(), b"changed portrait")
            network.assert_not_called()
