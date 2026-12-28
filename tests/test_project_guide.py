# SPDX-License-Identifier: MIT
"""Check navigation, roles and the two-page ECOS opening independently of the artwork."""
from copy import deepcopy
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import read_json
from pdfcheck import check_project_guide, expected_marks, planned_links
from structure import check_plan


class Guide(unittest.TestCase):
    def setUp(self):
        self.issue = read_json(ROOT / "issues/000/issue.json")
        self.rows = {a["id"]: a for a in self.issue["articles"]}
        self.story = self.rows["ecc"]
        self.guide = self.story["project_guide"]
        self.art = [a for a in read_json(ROOT / "issues/000/credits.json")["assets"]
                    if "ecos-projects" in a["used_in"]]

    def test_allocations(self):
        check_plan(self.issue)
        self.assertEqual([a["page"] for a in self.rows.values() if a.get("project_group") == "ecos"],
                         [44, 56, 62, 72, 74, 110])
        self.assertEqual(planned_links(self.issue)[7:14], [42, 44, 56, 62, 72, 74, 110])
        marks = dict(expected_marks(self.issue))
        self.assertEqual(marks["Project Spotlight / ECOS Official Projects"], 42)
        self.assertEqual(marks["Project Spotlight / ECOS Open Silicon Ecosystem"], 43)
        self.assertEqual({a["id"] for a in self.art}, {"factory-t1", "team-mark"})
        for key, wrong in [("pages", 1), ("art", ["factory-t1"]), ("file", "other.typ")]:
            original = self.guide[key]
            self.guide[key] = wrong
            with self.subTest(key=key), self.assertRaises(ValueError):
                check_plan(self.issue)
            self.guide[key] = original
        self.rows["studio"]["project_group"] = "external"
        with self.assertRaises(ValueError):
            check_plan(self.issue)

    def test_prior_edition_still_has_six_direct_links(self):
        from tour_fixture import before_tour
        before_tour(self.issue)
        check_plan(self.issue)
        del self.story["project_guide"]
        for r in self.rows.values():
            r.pop("project_group", None)
            if r["page"] >= 44:
                r["page"] -= 2
        self.issue["expected_pages"] -= 2
        check_plan(self.issue)
        self.assertEqual(len(list(expected_marks(self.issue))), 54)
        self.assertEqual(planned_links(self.issue)[7:13], [42, 54, 60, 70, 72, 108])

    def test_map_and_returns(self):
        pages = [dict(links=[], text="") for _ in range(251)]
        art = {a["id"]: a for a in self.art}
        mark, photo = art["team-mark"], art["factory-t1"]
        pages[1]["links"].append(dict(url=mark["source_url"]))
        pages[40]["links"].append(dict(page=42))
        pages[41]["text"] = self.guide["title"] + " ECOS Team ECOS T1"
        pages[41]["links"] = [dict(page=43)] + [dict(url=u) for u in
            (mark["source_url"], photo["source_url"], photo["reference_url"])]
        pages[42]["text"] = self.guide["map_title"]
        for n in (44, 56, 62, 72, 74, 110):
            pages[42]["links"].append(dict(page=n))
            pages[42]["text"] += f" P. {n} →"
            pages[n - 1]["links"].append(dict(page=43))
            pages[n - 1]["text"] = "ECOS MAP / 43"
        check_project_guide(self.rows, pages, self.art)
        for n, page in enumerate(pages):
            for index in range(len(page["links"])):
                bad = deepcopy(pages)
                del bad[n]["links"][index]
                with self.subTest(page=n+1, link=index), self.assertRaises(ValueError):
                    check_project_guide(self.rows, bad, self.art)
