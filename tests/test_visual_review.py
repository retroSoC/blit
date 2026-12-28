# SPDX-License-Identifier: MIT
"""The compact response must preserve the full comparison and visual coverage."""
import json
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import ROOT, digest, read_json, write_json
from compare import differences
from visual_review import link_changes, overview, review
from PIL import Image


class VisualReview(unittest.TestCase):
    def setUp(self):
        self.out = Path(self.enterContext(tempfile.TemporaryDirectory()))

    def pages(self, count):
        paths = []
        for n in range(1, count + 1):
            path = self.out / f"page-{n:03}.png"
            Image.new("RGB", (8, 12), (n % 256, n // 256, 217)).save(path)
            paths.append(path)
        return paths

    def test_every_page_once_and_spreads_stay_together(self):
        plan = read_json(ROOT / "issues/000/issue.json")
        order, views = overview(self.pages(plan["expected_pages"]), plan, self.out)
        self.assertEqual(order, "facing")
        seen = []
        single = next(a["page"] - 1 for a in plan["articles"] if "prelude" in a)
        for name, (first, last) in views.items():
            with Image.open(self.out / name) as image:
                colors = {rgb[0] + 256 * rgb[1]: count for count, rgb in image.getcolors(4096)
                          if rgb[2] == 217 and rgb[1] <= plan["expected_pages"] // 256}
            self.assertEqual(colors, {i: 96 for i in range(first, last + 1)})
            seen.extend(range(first, last + 1))
            # The standalone map changes the parity of the subsequent facing pages.
            if last < plan["expected_pages"]:
                self.assertEqual(last % 2, 1 if last < single else 0)
        self.assertEqual(seen, list(range(1, plan["expected_pages"] + 1)))

    def compare(self, before, after, counts=(2, 2), pixel=False, plan=None):
        paths = self.pages(max(counts))

        def side(links, count):
            pages = [dict(links=links)] + [dict(links=[]) for _ in range(count - 1)]
            return dict(title="Proof", pages=pages), paths[:count], ["font"]

        base = side(before, counts[0])
        candidate = side(after, counts[1])
        if pixel:
            path = self.out / "other.png"
            with Image.open(paths[-1]) as image:
                image.putpixel((0, 0), (0, 0, 0))
                image.save(path)
            candidate[1][-1] = path
        result = differences(base, candidate, self.out)
        result.update(base="old", head="new", tested="test", dirty=True, ppi=120,
                      images={"base": [digest(p) for p in base[1]],
                              "candidate": [digest(p) for p in candidate[1]]})
        path = self.out / "report.json"
        write_json(path, result)
        sha = digest(path)
        receipt = dict(result, report=str(path), sha256=sha, exit_code=0 if result["equivalent"] else 4)
        summary = review(receipt, base, candidate, plan or dict(expected_pages=2, articles=[]))
        self.assertEqual(digest(path), sha)
        self.assertEqual(summary["sha256"], sha)
        self.assertEqual(read_json(path), result)
        self.assertNotIn("images", summary)
        if plan:
            self.assertLess(len(json.dumps(summary)), len(json.dumps(receipt)) // 4)
        for key in ("base", "head", "tested", "dirty", "exit_code", "equivalent", "global_changes"):
            self.assertEqual(summary[key], receipt[key])
        return summary

    def test_no_changes(self):
        plan = read_json(ROOT / "issues/000/issue.json")
        summary = self.compare([], [], counts=(plan["expected_pages"],) * 2, plan=plan)
        self.assertTrue(summary["pixels_equal"])
        self.assertTrue(summary["equivalent"])
        self.assertEqual(summary["changed_count"], 0)
        self.assertEqual(summary["exit_code"], 0)

    def test_link_only_and_duplicate_annotations(self):
        old = dict(rect=[1, 2, 3, 4], url="https://example.org/a")
        new = dict(rect=old["rect"], url="https://example.org/b")
        summary = self.compare([old, old], [old, new])
        self.assertTrue(summary["pixels_equal"])
        self.assertFalse(summary["equivalent"])
        self.assertEqual(summary["exit_code"], 4)
        self.assertEqual(summary["annotations"]["1"], [dict(index=1, before=old, after=new)])
        self.assertEqual(summary["changed_pages"], {"1": {"links": True}})

    def test_internal_link_addition_and_removal(self):
        link = dict(page=3, position=["/Fit"], rect=[1, 2, 3, 4])
        empty, full = dict(pages=[dict(links=[])]), dict(pages=[dict(links=[link])])
        for before, after, removed, added in [(empty, full, None, link), (full, empty, link, None)]:
            changes = link_changes({"1": {"links": True}}, before, after)
            self.assertEqual(changes["1"], [dict(index=0, before=removed, after=added)])

    def test_large_delta_remains_available_in_full(self):
        links = [dict(url=f"https://example.org/{i}") for i in range(100)]
        summary = self.compare([], links)
        self.assertTrue(summary["details_omitted"])
        self.assertNotIn("annotations", summary)
        details = read_json(summary["review"])
        self.assertEqual([entry["after"] for entry in details["annotations"]["1"]], links)
        self.assertEqual(details["changed_pages"], {"1": {"links": True}})

    def test_one_pixel_cannot_be_hidden_by_overview(self):
        summary = self.compare([], [], pixel=True)
        self.assertFalse(summary["pixels_equal"])
        self.assertEqual(summary["changed_pages"]["2"]["pixels"], [0, 0, 1, 1])
        self.assertTrue((self.out / "detail-2.png").is_file())

    def test_unexpected_page_count_keeps_extra_page_visible(self):
        summary = self.compare([], [], counts=(2, 3))
        self.assertFalse(summary["pixels_equal"])
        self.assertEqual(summary["changed_pages"]["3"]["presence"], "added")
        self.assertIn("physical", summary["order"])
        self.assertEqual(list(summary["overviews"].values()), [[1, 3]])
