# SPDX-License-Identifier: MIT
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import compiler
from layout_stress import analyze, check_details, expand, perturb, RATIOS, run_case
from pdfcheck import LISTING_MM, check_navigation, inspect_pdf, listing_widths


class ReflowTests(unittest.TestCase):
    def test_source_anchors_and_sizing(self):
        text = "    " + "word " * 100
        for percent in (25, 50, 100):
            enlarged, markers = expand(text.rstrip(), percent)
            self.assertEqual(len(enlarged.split()), 100 + percent)
            self.assertIn(markers[0], enlarged)
        with self.assertRaises(ValueError):
            expand("#nothing", 50)

    def test_code_width(self):
        actual = (ROOT / "examples/blink/blink.v").read_text(encoding="utf-8")
        self.assertLess(max(listing_widths(actual, ROOT)), LISTING_MM)
        self.assertGreater(listing_widths("X"*120, ROOT)[0], LISTING_MM)

    def test_image_cases(self):
        from xml.etree import ElementTree
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            src = root / "issues/000/assets"
            src.mkdir(parents=True)
            for case, (w, h) in RATIOS.items():
                perturb(root, case)
                svg = ElementTree.parse(src / "die.svg").getroot()
                self.assertEqual(svg.attrib["viewBox"], f"0 0 {w*100} {h*100}")

    def test_stale_toc_even_when_count_is_unchanged(self):
        issue = json.loads((ROOT / "issues/000/issue.json").read_text(encoding="utf-8"))
        pages = [dict(text="", links=[], outside=[]) for _ in range(72)]
        for article in issue["articles"]:
            pages[article["page"] - 1]["text"] = article["title"]
        pages[1]["links"] = [dict(page=i) for i in (6,4,6,10,46)]
        pages[2]["links"] = [dict(page=i) for i in (50,54,58,62,66)]
        self.assertFalse(analyze(issue, dict(pages=pages), [])["flags"])
        pages[5]["text"], pages[6]["text"] = "", pages[5]["text"]
        flags = analyze(issue, dict(pages=pages), ["MISSING"])["flags"]
        self.assertEqual(set(flags), {"contents-targets", "spread-parity", "missing-marker"})

    def test_local_rehearsal_and_displaced_details(self):
        from PIL import Image
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "proof"
            info = run_case("rehearsal", dest, compiler()[0])
            self.assertEqual(info["pages"], 74)
            self.assertEqual(info["article_starts"], [4, 6, 12, 48, 52, 56, 60, 64, 68, 70, 72, 74])
            self.assertEqual(info["destinations"], [6, 4, 6, 12, 48, 52, 56, 60, 64, 68])
            self.assertGreater(info["checked_paragraphs"], 0)
            with Image.open(dest / "pages/page-07.png") as png:
                image = png.convert("RGB")
                # A nonblank page can still lose one entire detail.
                image.paste("white", (image.width // 2, 0, image.width, image.height // 2))
                with self.assertRaisesRegex(ValueError, "Y detail"):
                    check_details(image)

    def test_bad_printed_numbers_with_correct_link_targets(self):
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "control"
            run_case("baseline", dest, compiler()[0])
            issue = json.loads((ROOT / "issues/000/issue.json").read_text(encoding="utf-8"))
            pages = inspect_pdf(dest / "blit-000.pdf")["pages"]
            check_navigation(issue, pages)
            pages[2]["text"] = pages[2]["text"].replace("66 COMMUNITY", "066 COMMUNITY")
            with self.assertRaisesRegex(ValueError, "Contents label for community"):
                check_navigation(issue, pages)
            pages[2]["text"] = pages[2]["text"].replace("066 COMMUNITY", "66 COMMUNITY")
            pages[-1]["text"] = pages[-1]["text"].replace("page 61", "page 63")
            with self.assertRaisesRegex(ValueError, "Closing lab reference"):
                check_navigation(issue, pages)

    def test_extended_caption_keeps_the_listing_and_step_together(self):
        with TemporaryDirectory() as tmp:
            info = run_case("caption", Path(tmp) / "long-caption", compiler()[0])
            self.assertEqual(set(info["flags"]), {"page-count", "contents-targets", "spread-parity"})
