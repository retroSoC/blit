# SPDX-License-Identifier: MIT
"""Reproduce the printed classroom and framebuffer evidence without a PDK."""
import json
from pathlib import Path
import subprocess
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import digest, read_json
from structure import check_plan, require_frozen
from pdfcheck import check_cover, planned_links, expected_marks

ISSUE = ROOT / "issues/000"


class Inaugural(TestCase):
    def test_via_tradeoff(self):
        runs = json.loads(subprocess.check_output(
            [sys.executable, "-B", "examples/pathfinding/layers.py"], cwd=ROOT))
        self.assertEqual(runs, read_json(ISSUE / "assets/classroom/layers.json"))
        self.assertEqual([x["cost"] for x in runs["runs"]], [13, 17])
        for row in runs["runs"]:
            for a, b in zip(row["path"], row["path"][1:]):
                self.assertEqual(sum(abs(x-y) for x, y in zip(a, b)), 1)
                if a[2] != b[2]:
                    self.assertIn(a[:2], runs["portals"])
            self.assertEqual(row["cost"], row["moves"] + row["price"] * len(row["vias"]))

    def test_framebuffer_and_playback(self):
        from tempfile import TemporaryDirectory
        with TemporaryDirectory() as folder:
            data = json.loads(subprocess.check_output(
                [sys.executable, "-B", "examples/face/face.py", "--json", "--pbm", folder], cwd=ROOT))
            self.assertEqual(data, read_json(ISSUE / "assets/community/frames.json"))
            self.assertEqual(sum(t for _, t in data["timeline"]), 2000)
            for state, lines in data["frames"].items():
                blob = (Path(folder) / (state + ".pbm")).read_bytes()
                self.assertTrue(blob.startswith(b"P4\n48 32\n"))
                frame = blob.split(b"\n", 2)[2]
                self.assertEqual(len(frame), 192)
                self.assertEqual("".join(lines), "".join(f"{n^255:08b}" for n in frame))
            self.assertEqual(data["frames"]["happy"][10][11], "1")

    def test_sky130_evidence(self):
        data = read_json(ISSUE / "assets/tools/flow.json")
        for path in ("blink/blink.v", "rtl-to-gds/clock.sdc", "rtl-to-gds/config.mk"):
            full = ROOT / "examples" / path
            self.assertEqual(data["sha256"][full.name], digest(full))
        self.assertEqual(data["top"], "blink")
        self.assertEqual(data["passes"][-1], data["drc"])
        self.assertEqual(data["passes"], [68, 28, 7, 0])
        self.assertEqual(len(data["layers"]), 6)
        self.assertTrue(all(layer["path"].startswith("M") for layer in data["layers"]))

    def test_cover_links_and_historical_teasers(self):
        issue = read_json(ISSUE / "issue.json")
        cover = issue["articles"][0]
        rows = {row["id"]: row for row in issue["articles"]}
        self.assertEqual(cover["teasers"], ["layout", "community"])
        r1 = rows["retrosoc"]["page"]
        self.assertEqual(planned_links(issue).count(r1), 2)
        self.assertEqual(dict(expected_marks(issue))[rows["retrosoc"]["title"]], r1)
        pages = str(issue["expected_pages"])
        page = dict(text="© ECOS / " + cover["layout_caption"] + "\n" + pages + " PAGES",
                    links=[dict(page=rows[name]["page"]) for name in cover["teasers"]])
        check_cover(issue, page)
        for wrong in ("Full layout", "First tapeout\nwith ECOS open source EDA"):
            with self.assertRaisesRegex(ValueError, "single-line"):
                check_cover(issue, {**page, "text": "© ECOS / " + wrong + "\n" + pages + " PAGES"})
        with self.assertRaisesRegex(ValueError, "old cover"):
            check_cover(issue, {**page, "text": page["text"] + "\nThe retroSoC R1 Family / 44"})
        with self.assertRaisesRegex(ValueError, "page count"):
            check_cover(issue, {**page, "text": page["text"].replace(pages, str(int(pages) + 2))})
        page["links"].append(dict(page=r1))
        with self.assertRaisesRegex(ValueError, "destinations"):
            check_cover(issue, page)

        # The pre-M5 cover still had the R1 teaser and the shorter credit.
        cover.pop("teasers")
        cover.pop("layout_caption")
        issue["editorial"].pop("tapeout_evidence")
        page["text"] = "© ECOS / Full layout\nThe retroSoC R1 Family / 44 " + pages + " PAGES"
        check_plan(issue)
        check_cover(issue, page)
        page["links"].pop()
        with self.assertRaisesRegex(ValueError, "destinations"):
            check_cover(issue, page)

    def test_unverified_edition_is_blocked(self):
        record = read_json(ISSUE / "issue.json")
        with self.assertRaises(ValueError):
            require_frozen(record)
        record["status"] = "reviewed"
        record["publication_date"] = "2027-02-01"
        record["editorial"]["stage"] = "frozen"
        for row in record["articles"]:
            row.update(stage="frozen", technical_review="test-only")
        with self.assertRaisesRegex(ValueError, "die annotations"):
            check_plan(record)
        desk = record["editorial"]
        desk["cover_verification"] = dict.fromkeys(desk["cover_verification"], "test-only")
        for value in (None, "   "):
            desk["tapeout_evidence"] = value
            with self.assertRaisesRegex(ValueError, "first tapeout"):
                check_plan(record)
        desk["tapeout_evidence"] = "test-only"
        require_frozen(record)
