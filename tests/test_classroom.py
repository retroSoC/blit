# SPDX-License-Identifier: MIT
"""Shared openers, real-person credits and physical-design preview data."""
from copy import deepcopy
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from common import read_json
from pdfcheck import article_starts, expected_marks
from structure import check_people, check_plan


class ClassroomSeries(unittest.TestCase):
    def setUp(self):
        self.path = ROOT / 'issues/000'
        self.issue = read_json(self.path / 'issue.json')
        self.rows = self.issue['articles']
        self.preview, self.lesson = [r for r in self.rows if r['template'] == 'classroom']

    def test_pair(self):
        check_plan(self.issue)
        self.assertEqual(self.preview['page'] + self.preview['pages'] + self.lesson['prelude']['pages'], self.lesson['page'])
        self.assertEqual(self.preview['byline_offset'], 1)
        self.assertNotIn('opener', self.lesson)
        self.assertEqual(dict(expected_marks(self.issue))['Classroom / Section opener'], 230)
        self.lesson['toc_group'] = 'projects'
        with self.assertRaises(ValueError):
            check_plan(self.issue)

    def test_extra_opener(self):
        self.lesson['opener'] = deepcopy(self.preview['opener'])
        with self.assertRaises(ValueError):
            check_plan(self.issue)

    def test_wrong_bio_leaf(self):
        for value in [-1, 4, False, 1.5]:
            self.preview['byline_offset'] = value
            with self.assertRaises(ValueError):
                check_people(read_json(self.path / 'people.json'), self.issue, read_json(self.path / 'credits.json'))

    def test_two_titles_on_poster_do_not_count_as_articles(self):
        texts = [''] * self.issue['expected_pages']
        texts[163] = self.preview['title'] + ' ' + self.lesson['title']
        for row in (self.preview, self.lesson):
            self.assertIsNone(article_starts(self.issue, texts)[self.rows.index(row)-2])

    def test_preview_coverage(self):
        outline = read_json(self.path / 'course-outline.json')
        self.assertEqual([s['landmark'] for s in outline['stops']], ['Market', 'Station', 'Atelier', 'Tower', 'Bridge'])
        self.assertEqual(outline['loop'], ['Predict', 'Observe', 'Change', 'Verify'])
        words = len((' '.join(outline['intro']) + ' ' + outline['aside']).split())
        self.assertTrue(180 <= words <= 230)

    def test_one_map_only(self):
        self.assertEqual(self.lesson["page"], 237)
        self.assertEqual(dict(expected_marks(self.issue))["Classroom / A* route map"], 236)
        plate = self.lesson["prelude"]
        for key, value in [("pages", 2), ("pages", True), ("art", []), ("file", "other.typ")]:
            bad = deepcopy(self.issue)
            next(a for a in bad["articles"] if a["id"]=="classroom")["prelude"][key] = value
            with self.assertRaises(ValueError):
                check_plan(bad)
        self.preview["prelude"] = plate
        with self.assertRaises(ValueError):
            check_plan(self.issue)

    def test_reader_spreads_and_linked_release(self):
        from classroom_review import sheets
        groups = sheets(self.issue)
        self.assertEqual([n for group in groups for n in group], list(range(1, 318)))
        self.assertEqual(groups[117:120], [(234, 235), (236,), (237, 238)])
        self.assertEqual(groups[-2:], [(315, 316), (317,)])
        self.assertEqual(len(groups), 160)

    def test_only_selected_city_art_is_required(self):
        assets = read_json(self.path / "credits.json")["assets"]
        images = [row for row in assets if row["id"].startswith("city-illustration")]
        self.assertEqual([row["id"] for row in images], ["city-illustration-final"])
        art = images[0]
        self.assertEqual(self.preview["hero_art"], art["id"])
        self.assertEqual(self.preview["hero_width_mm"], 142)
        self.assertEqual(art["release_tag"], "issue-000-assets-v1.0.7")
        self.assertEqual(art["used_in"], ["physical-design", "credits"])
        self.assertEqual(art["creator"], "Yuchi Miao")
        self.assertEqual(art["credit_text"], "AI-assisted illustration by Yuchi Miao")
        self.assertEqual(art["license"], "CC-BY-4.0")
        self.assertEqual(art["sha256"], "234a29f5e4bfadcd0deb43993b0098a3128e63813216020a0299b00c2b2fa683")
        self.assertIn("/first-party/", art["path"])
