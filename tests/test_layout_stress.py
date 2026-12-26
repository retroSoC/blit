# SPDX-License-Identifier: MIT
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import compiler, digest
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
            pages[article["page"] - 1]["text"] = article["title"] + " OPEN SILICON MONTHLY"
            if "opener" in article:
                pages[article["page"] - 3]["text"] = article["title"]
        pages[1]["links"] = [dict(page=i) for i in (34, 4, 6, 8, 12, 28, 34, 42, 54, 60, 66, 68, 104, 68, 74, 86, 92, 100, 102)]
        pages[2]["links"] = [dict(page=i) for i in (112, 117, 125, 133, 141, 149, 159, 165, 195)]
        self.assertFalse(analyze(issue, dict(pages=pages), [])["flags"])
        pages[33]["text"], pages[34]["text"] = "", pages[33]["text"]
        flags = analyze(issue, dict(pages=pages), ["MISSING"])["flags"]
        self.assertEqual(set(flags), {"contents-targets", "spread-parity", "missing-marker"})

    def test_local_rehearsal_and_displaced_details(self):
        from PIL import Image
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "proof"
            info = run_case("rehearsal", dest, compiler()[0])
            self.assertEqual(info["pages"], 199)
            self.assertEqual(info["article_starts"], [4, 6, 8, 12, 28, 34, 44, 56, 62, 68, 70, 106, 114, 119, 127, 135, 143, 151, 161, 167, 169, 173, 177, 181, 195, 197, 199])
            self.assertEqual(info["destinations"], [34, 4, 6, 8, 12, 28, 34, 44, 56, 62, 68, 70, 106, 70, 76, 88, 94, 102, 104, 114, 119, 127, 135, 143, 151, 161, 167, 197])
            self.assertGreater(info["checked_paragraphs"], 0)
            with Image.open(dest / "pages/page-035.png") as png:
                image = png.convert("RGB")
                # A nonblank page can still lose one entire detail.
                image.paste("white", (image.width // 2, 0, image.width, image.height // 2))
                with self.assertRaisesRegex(ValueError, "Y detail"):
                    check_details(image, 35)

    def test_bad_printed_numbers_with_correct_link_targets(self):
        with TemporaryDirectory() as tmp:
            dest = Path(tmp) / "control"
            # Use the actual inspection from run_case only for an identical copy.
            inspected = {}

            def inspect(path):
                doc = inspect_pdf(path)
                inspected[digest(path)] = doc["pages"]
                return doc

            with patch("layout_stress.inspect_pdf", side_effect=inspect):
                run_case("baseline", dest, compiler()[0])
            issue = json.loads((ROOT / "issues/000/issue.json").read_text(encoding="utf-8"))
            pages = inspected[digest(dest / "blit-000.pdf")]
            check_navigation(issue, pages)
            link = next(x for x in pages[25]["links"] if "page" in x)
            link["page"] = 26
            with self.assertRaisesRegex(ValueError, "Opener should link"):
                check_navigation(issue, pages)
            link["page"] = 28
            intro = pages[26]["text"]
            pages[26]["text"] = intro.replace("Tiny Tapeout", "Altered")
            with self.assertRaisesRegex(ValueError, "editor's note"):
                check_navigation(issue, pages)
            pages[26]["text"] = intro
            index = pages[1]["text"]
            pages[1]["text"] = index.replace("PROJECT SPOTLIGHT", "")
            with self.assertRaisesRegex(ValueError, "single heading"):
                check_navigation(issue, pages)
            pages[1]["text"] = index
            pages[2]["text"] = pages[2]["text"].replace("159\nCOMMUNITY", "0159\nCOMMUNITY")
            with self.assertRaisesRegex(ValueError, "Contents label for community"):
                check_navigation(issue, pages)
            pages[2]["text"] = pages[2]["text"].replace("0159\nCOMMUNITY", "159\nCOMMUNITY")
            pages[-3]["text"] = pages[-3]["text"].replace("page 144", "page 146")
            with self.assertRaisesRegex(ValueError, "Closing lab reference"):
                check_navigation(issue, pages)

    def test_extended_caption_keeps_the_listing_and_step_together(self):
        with TemporaryDirectory() as tmp:
            info = run_case("caption", Path(tmp) / "long-caption", compiler()[0])
            self.assertEqual(set(info["flags"]), {"page-count", "contents-targets", "spread-parity"})
