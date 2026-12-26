# SPDX-License-Identifier: MIT
"""Verify the Factory insert independently of the live schedule."""
from pathlib import Path
from copy import deepcopy
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from common import read_json, digest
from structure import check_plan, check_factory_art
from pdfcheck import check_factory, planned_links, expected_marks
from classroom_review import sheets


class FactoryEdition(unittest.TestCase):
    def setUp(self):
        self.issue = read_json('issues/000/issue.json')
        self.board = read_json(ROOT / "issues/000/factory.json")
        self.art = [a for a in read_json(ROOT / "issues/000/credits.json")["assets"] if "factory" in a["used_in"]]
        self.rows = {v['id']: v for v in self.issue['articles']}
        self.first = self.rows['factory']['page']

    def test_reader(self):
        check_plan(self.issue)
        self.assertEqual([r['page'] for r in self.rows.values() if r.get('toc_group') == 'projects'],
                         [42, 54, 60, 70, 72, 108])
        self.assertEqual(dict(expected_marks(self.issue))['Project Spotlight / ECOS Factory'], 60)
        self.assertEqual(len(list(expected_marks(self.issue))), 54)
        self.assertEqual(planned_links(self.issue).count(self.first), 1)
        self.assertEqual(len(sheets(self.issue)), 102)
        self.assertIn((120,), sheets(self.issue))
        self.assertEqual(self.issue['status'], 'prototype')
        self.assertFalse(self.issue['publication_date'])

    def test_bad_allocation(self):
        for key, wrong in [('page', 62), ('pages', 8), ('author', 'yuchi-miao')]:
            issue = deepcopy(self.issue)
            next(r for r in issue['articles'] if r['id'] == 'factory')[key] = wrong
            with self.subTest(key=key), self.assertRaises(ValueError):
                check_plan(issue)

    def test_views(self):
        from PIL import Image
        check_factory_art(self.board, self.art)
        self.assertEqual(len(self.art), 23)
        for image in self.art:
            self.assertEqual(image["storage"], "github-release")
            batch = "11" if image["id"].startswith("factory-ip-") else "10"
            self.assertEqual(image["release_tag"], "issue-000-assets-v1.0." + batch)
            path = ROOT / image["path"]
            self.assertEqual(digest(path), image['sha256'])
            self.assertEqual(path.suffix, ".png")
            self.assertEqual(image["creator"], "ECOS Team")
            with Image.open(path) as f:
                self.assertEqual(list(f.size), image['dimensions'])
                self.assertGreaterEqual(f.width * 25.4 / image['print_mm'], 300)
        board = self.board['shuttles']
        self.assertEqual([s['code'] for s in board], ['ECOS55-2512', 'ECOS55-2610', 'ECOS55-2704'])
        self.assertEqual(board[2]['templates'], ['MPW'])

    def test_illustration_and_schedule_boundaries(self):
        schedule = deepcopy(self.board)
        schedule["shuttles"][-1]["templates"].append("Frame")
        with self.assertRaises(ValueError):
            check_factory_art(schedule, self.art)
        for key, bad in [("order", dict(offset=3)), ("display", dict(crop_xywh=[1, 0, 900, 600])),
                         ("submission", dict(print_mm=100)), ("ring", dict(creator="Unknown"))]:
            with self.subTest(key=key), self.assertRaises(ValueError):
                copies = deepcopy(self.art)
                next(a for a in copies if a["id"] == "factory-" + key).update(bad)
                check_factory_art(self.board, copies)

    def test_memory_and_gallery(self):
        for field, bad in (("bits", 80), ("files", 15), ("instance", "other"), ("mux", 8)):
            copy = deepcopy(self.board)
            copy["memory"][0][field] = bad
            with self.subTest(field=field), self.assertRaises(ValueError):
                check_factory_art(copy, self.art)
        for key, bad in [("wafer", dict(path="wafer.svg")), ("sram", dict(offset=5)),
                         ("rom", dict(reference_url="https://factory.openecos.com/ip/sram")),
                         ("mpc-symbol", dict(crop_xywh=[0, 0, 800, 800]))]:
            with self.subTest(key=key), self.assertRaises(ValueError):
                copies = deepcopy(self.art)
                next(a for a in copies if a["id"] == "factory-ip-" + key).update(bad)
                check_factory_art(self.board, copies)
        self.assertEqual(sum(c["count"] for c in self.board["categories"]), 26)
        self.assertEqual([a["words"] * a["bits"] for a in self.board["memory"]], [32768, 32768])

    def test_every_citation_and_exit(self):
        pages = [dict(links=[], text='Blit ECOS Team') for _ in range(201)]
        pages[1]['links'].append(dict(page=60))
        pages[59]['links'] = [dict(page=n) for n in (59, 61, 62, 66, 68)]
        pages[59]['text'] += ' By Blit Editorial Team'
        for n in range(60, 69):
            pages[n]['links'].append(dict(page=60))
        pages[68]["links"].append(dict(page=70))
        for n in range(60, 67):
            pages[n]["links"].append(dict(page=n + 2))
        for n, m in enumerate(self.board["memory"], 63):
            pages[n]["text"] += " ".join([m["instance"], "4 KiB", self.board["corner"],
                f"{m['area']:,}", str(m["access_ps"] / 1000), "A[9:0]", "Q[31:0]", "GWEB" if n == 63 else ".romcode"])
        for row in self.board['shuttles']:
            pages[60]['text'] += ' '.join(row[k] for k in ('code', 'state', 'deadline'))
            pages[60]["text"] += " / ".join(row["templates"])
        for photo in self.art:
            links = pages[59 + photo["offset"]]["links"]
            links.append(dict(url=photo["reference_url"]))
            links.append(dict(url=photo["source_url"]))
        check_factory(self.issue, self.rows, pages)
        for n, i in [(1, 0), (59, 0), (59, 1), (60, -2), (63, 0), (64, 1), (68, 1)]:
            bad = deepcopy(pages)
            del bad[n]['links'][i]
            with self.subTest(page=n), self.assertRaises(ValueError):
                check_factory(self.issue, self.rows, bad)
