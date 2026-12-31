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
        self.team = next(row for row in self.issue["articles"] if row["id"] == "ecos-team")
        self.assets = {a["id"]: a for a in read_json(ROOT / "issues/000/credits.json")["assets"]
                       if "ecos-team" in a["used_in"]}

    def test_public_spreads_and_navigation(self):
        check_plan(self.issue)
        self.assertEqual(self.issue["expected_pages"], 317)
        rows = self.issue["articles"]
        self.assertEqual([a["id"] for a in rows[2:7]],
                         ["founding", "people", "ecos-team", "ecos-milestones", "briefs"])
        self.assertEqual((self.team["page"], self.team["pages"], rows[5]["page"]), (8, 4, 12))
        self.assertEqual(len({a.get("toc_group", a["id"]) for a in rows if a["in_toc"]}), 14)
        marks = list(expected_marks(self.issue))
        self.assertEqual(len(marks), 72)
        self.assertEqual(marks[6], ("Founders / ECOS Team Milestones", 12))
        self.assertEqual(marks[4:6], [("Founders / ECOS Team", 8), ("Founders / The Chip Wall", 10)])
        self.assertEqual(planned_links(self.issue),
                         [34, 4, 6, 8, 12, 28, 34, 42, 44, 56, 62, 72, 74, 110, 74, 80, 92, 98, 106, 108, 116, 118, 126, 134, 142, 150, 158, 166, 174, 182, 190, 198, 206, 214, 222, 232, 237, 245, 253, 261, 269, 279, 285, 315])
        self.assertEqual(self.issue["authors"][0]["credit"], "Blit Editorial Team")
        bylines = {a["id"]: a["credit"] for a in self.issue["authors"]}
        self.assertEqual(bylines[self.team["author"]], "ECOS Team")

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
                self.assertEqual(plates[code]["page"], 10 if prefix == "S" else 11)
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
            next(r for r in wrong["articles"] if r["id"] == "ecos-team").update(fields)
            with self.assertRaises(ValueError):
                check_plan(wrong)
        group = self.team["collections"][-1]["plates"]
        group[6], group[7] = group[7], group[6]
        with self.assertRaisesRegex(ValueError, "ECOS2507"):
            check_plan(self.issue)

    def test_historical_spread(self):
        current_marks = len(list(expected_marks(self.issue)))
        for key in ("chapters", "collections"):
            self.team.pop(key)
        self.team["pages"] = 2
        for row in self.issue["articles"][5:]:
            row["page"] -= 2
        self.issue["expected_pages"] -= 2
        check_plan(self.issue)
        self.assertEqual(len(list(expected_marks(self.issue))), current_marks - 1)
