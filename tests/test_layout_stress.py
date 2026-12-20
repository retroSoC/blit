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
        pages = [dict(text="", links=[], outside=[]) for _ in range(issue["expected_pages"])]
        for article in issue["articles"]:
            pages[article["page"] - 1]["text"] = article["title"]
        pages[1]["links"] = [dict(page=i) for i in (16, 4, 6, 8, 12, 16, 24, 26, 26, 32, 44, 50, 58, 60)]
        pages[2]["links"] = [dict(page=i) for i in (62, 68, 74, 80, 86, 94, 100, 130)]
        self.assertFalse(analyze(issue, dict(pages=pages), [])["flags"])
        pages[15]["text"], pages[16]["text"] = "", pages[15]["text"]
        flags = analyze(issue, dict(pages=pages), ["MISSING"])["flags"]
        self.assertEqual(set(flags), {"contents-targets", "spread-parity", "missing-marker"})

    def test_local_rehearsal_and_displaced_details(self):
        from PIL import Image
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "proof"
            info = run_case("rehearsal", dest, compiler()[0])
            self.assertEqual(info["pages"], 134)
            self.assertEqual(info["article_starts"], [4, 6, 8, 12, 16, 26, 28, 64, 70, 76, 82, 88, 96, 102, 104, 108, 112, 116, 130, 132, 134])
            self.assertEqual(info["destinations"], [16, 4, 6, 8, 12, 16, 26, 28, 28, 34, 46, 52, 60, 62, 64, 70, 76, 82, 88, 96, 102, 132])
            self.assertGreater(info["checked_paragraphs"], 0)
            with Image.open(dest / "pages/page-017.png") as png:
                image = png.convert("RGB")
                # A nonblank page can still lose one entire detail.
                image.paste("white", (image.width // 2, 0, image.width, image.height // 2))
                with self.assertRaisesRegex(ValueError, "Y detail"):
                    check_details(image, 17)

    def test_bad_printed_numbers_with_correct_link_targets(self):
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "control"
            run_case("baseline", dest, compiler()[0])
            issue = json.loads((ROOT / "issues/000/issue.json").read_text(encoding="utf-8"))
            pages = inspect_pdf(dest / "blit-000.pdf")["pages"]
            check_navigation(issue, pages)
            index = pages[1]["text"]
            pages[1]["text"] = index.replace("PROJECT SPOTLIGHT", "")
            with self.assertRaisesRegex(ValueError, "single heading"):
                check_navigation(issue, pages)
            pages[1]["text"] = index
            pages[2]["text"] = pages[2]["text"].replace("94\nCOMMUNITY", "094\nCOMMUNITY")
            with self.assertRaisesRegex(ValueError, "Contents label for community"):
                check_navigation(issue, pages)
            pages[2]["text"] = pages[2]["text"].replace("094\nCOMMUNITY", "94\nCOMMUNITY")
            pages[-3]["text"] = pages[-3]["text"].replace("page 83", "page 85")
            with self.assertRaisesRegex(ValueError, "Closing lab reference"):
                check_navigation(issue, pages)

    def test_extended_caption_keeps_the_listing_and_step_together(self):
        with TemporaryDirectory() as tmp:
            info = run_case("caption", Path(tmp) / "long-caption", compiler()[0])
            self.assertEqual(set(info["flags"]), {"page-count", "contents-targets", "spread-parity"})
