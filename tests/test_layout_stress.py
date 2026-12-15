# SPDX-License-Identifier: MIT
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from layout_stress import analyze, expand, perturb, RATIOS
from pdfcheck import LISTING_MM, listing_widths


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
        pages = [dict(text="", links=[], outside=[]) for _ in range(8)]
        for article in issue["articles"]:
            pages[article["page"] - 1]["text"] = article["title"]
        pages[1]["links"] = [dict(page=i) for i in (4,3,4,6,8)]
        self.assertFalse(analyze(issue, dict(pages=pages), [])["flags"])
        pages[3]["text"], pages[4]["text"] = "", pages[3]["text"]
        flags = analyze(issue, dict(pages=pages), ["MISSING"])["flags"]
        self.assertEqual(set(flags), {"contents-targets", "spread-parity", "missing-marker"})
