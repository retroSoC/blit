# SPDX-License-Identifier: MIT
"""Verify public founders navigation, release pins and the logo exception."""
from copy import deepcopy
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import check_download
from common import read_json
from pdfcheck import expected_marks, planned_links
from structure import check_plan
from svg_asset import ECOS_MARK_SHA256, inspect_svg
from team_review import gallery


class FoundersProof(TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.team = self.issue["articles"][3]
        self.assets = {a["id"]: a for a in read_json(ROOT / "issues/000/credits.json")["assets"]
                       if "ecos-team" in a["used_in"]}

    def test_public_spreads_and_navigation(self):
        check_plan(self.issue)
        self.assertEqual(self.issue["expected_pages"], 120)
        rows = self.issue["articles"]
        self.assertEqual([a["id"] for a in rows[2:5]], ["founding", "ecos-team", "briefs"])
        self.assertEqual((rows[3]["page"], rows[3]["pages"], rows[4]["page"]), (6, 4, 10))
        self.assertEqual(sum(a["in_toc"] for a in rows), 13)
        marks = list(expected_marks(self.issue))
        self.assertEqual(len(marks), 33)
        self.assertEqual(marks[2:4], [("Founders / ECOS Team", 6), ("Founders / The Chip Wall", 8)])
        self.assertEqual(planned_links(self.issue),
                         [12, 4, 6, 10, 12, 20, 20, 26, 38, 44, 52, 54, 56, 62, 68, 74, 80, 88, 94, 118])
        self.assertEqual(self.issue["authors"][0]["credit"], "Blit Editorial Team")
        bylines = {a["id"]: a["credit"] for a in self.issue["authors"]}
        self.assertEqual(bylines[rows[3]["author"]], "ECOS Team")

    def test_layout_provenance(self):
        plates = gallery(self.team)
        earlier = {"S02": "team-student", "C03": "team-collaboration",
                   "E02": "team-compiler", "E07": "team-shuttle"}
        self.assertEqual({k: plates[k]["id"] for k in earlier}, earlier)
        numbers = {"S": range(1, 10), "C": [16, 17, 18, 21], "E": [10, 11, 12, 13, 14, 15, 19, 20]}
        for prefix, series in numbers.items():
            for i, number in enumerate(series, 1):
                code = f"{prefix}{i:02}"
                self.assertEqual(plates[code]["id"], earlier.get(code, f"team-plate-{number:02}"))
                self.assertEqual(plates[code]["page"], 8 if prefix == "S" else 9)
        self.assertEqual({p["id"] for p in plates.values()} | {"team-mark"}, set(self.assets))
        self.assertEqual(len({a["sha256"] for a in self.assets.values()}), 22)
        for name, a in self.assets.items():
            check_download("000", a)
            patch = 2 if name in earlier.values() else 3
            self.assertEqual(a["release_tag"], f"issue-000-assets-v1.0.{patch}")
            self.assertEqual(a["credit_text"], "ECOS Team")
            self.assertIn("credits", a["used_in"])
            self.assertIn("/founders/first-party/", a["path"])
        self.assertIn("External collaboration", self.assets["team-collaboration"]["modifications"])
        self.assertIn("Software", self.assets["team-plate-20"]["modifications"])

    def test_logo_is_byte_pinned(self):
        mark = ROOT / self.assets["team-mark"]["path"]
        self.assertEqual(inspect_svg(mark)["sha256"], ECOS_MARK_SHA256)
        with TemporaryDirectory() as folder:
            copy = Path(folder) / mark.name
            for data in [mark.read_bytes() + b"\n", mark.read_bytes().replace(b"#ff710d", b"#ffffff"),
                         mark.read_bytes().replace(b"</svg>", b"<script/></svg>")]:
                copy.write_bytes(data)
                with self.assertRaises(ValueError):
                    inspect_svg(copy)

    def test_invalid_insertions(self):
        for fields in (dict(template="founding"), dict(author="editors"), dict(in_toc=False),
                       dict(collections=[]), dict(pages=3)):
            wrong = deepcopy(self.issue)
            wrong["articles"][3].update(fields)
            with self.assertRaises(ValueError):
                check_plan(wrong)
        group = self.team["collections"][-1]["plates"]
        group[6], group[7] = group[7], group[6]
        with self.assertRaisesRegex(ValueError, "ECOS2507"):
            check_plan(self.issue)

    def test_historical_spread(self):
        for key in ("chapters", "collections"):
            self.team.pop(key)
        self.team["pages"] = 2
        for row in self.issue["articles"][4:]:
            row["page"] -= 2
        self.issue["expected_pages"] -= 2
        check_plan(self.issue)
        self.assertEqual(len(list(expected_marks(self.issue))), 32)
