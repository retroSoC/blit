# SPDX-License-Identifier: MIT
"""Check the editable plan, the identity of a spread, and the computed exercise."""
from collections import deque
from io import BytesIO
import json
from pathlib import Path
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "examples/pathfinding"))

from astar import GOAL, START, WALLS, neighbors, solve
from structure import check_plan
from common import compiler, read_json


class Edition(unittest.TestCase):
    def test_caption_letters_are_centered(self):
        from PIL import Image

        # Black paper isolates the disk, and a second mask isolates the white ink.
        # At 508 ppi a 5 mm marker spans 100 pixels. Allow for font side bearings.
        cmd = [str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
               "--ignore-system-fonts", "--ignore-embedded-fonts", "--format", "png",
               "--ppi", "508", "-", "-"]
        for letter in "ABCD":
            with self.subTest(letter=letter):
                source = ('#import "/templates/components.typ": cap\n'
                          '#set page(width: 18mm, height: auto, margin: 0pt, fill: black)\n'
                          f'#cap("{letter}")[]')
                png = subprocess.check_output(cmd, cwd=ROOT, input=source.encode())
                image = Image.open(BytesIO(png)).convert("L")
                disk = image.getbbox()
                glyph = image.point(lambda v: 255 if v > 180 else 0).getbbox()
                self.assertIsNotNone(glyph)
                for axis in (0, 1):
                    center = (disk[axis] + disk[axis + 2]) / 2
                    self.assertAlmostEqual((glyph[axis] + glyph[axis + 2]) / 2, center, delta=2)

    def test_budget_overlap_and_missing_template(self):
        for article, field, value in (
            ("briefs", "pages", 3), ("layout", "page", 5), ("classroom", "template", "feature"),
            ("retrosoc", "in_toc", False), ("blink", "trace_offset", None), ("cover", "title", "Another issue"),
        ):
            with self.subTest(article=article, field=field):
                issue = read_json(ROOT / "issues/000/issue.json")
                row = next(a for a in issue["articles"] if a["id"] == article)
                row[field] = row["pages"] if field == "trace_offset" else value
                with self.assertRaises(ValueError):
                    check_plan(issue)

    def test_route_against_breadth_first_search(self):
        data = read_json(ROOT / "issues/000/assets/classroom/search.json")
        actual = solve()
        # JSON encodes tuples as arrays.
        self.assertEqual(json.loads(json.dumps(actual)), {k: data[k] for k in actual})
        self.assertEqual(data["uniform_visits"], len(solve(estimate=lambda p: 0)["steps"]))
        for walls, expected in ((WALLS, 17), (WALLS - {(4, 3)}, 13)):
            path = solve(walls)["path"]
            self.assertEqual((path[0], path[-1]), (START, GOAL))
            for p, q in zip(path, path[1:]):
                self.assertIn(q, neighbors(p, walls))
            queue, seen = deque([(START, 0)]), {START}
            while queue:
                cell, steps = queue.popleft()
                if cell == GOAL:
                    break
                for q in neighbors(cell, walls):
                    if q not in seen:
                        seen.add(q)
                        queue.append((q, steps + 1))
            self.assertEqual(steps, expected)
            self.assertEqual(len(path) - 1, steps)
        with self.assertRaisesRegex(ValueError, "No path"):
            solve(WALLS | {(4, 5), (4, 6)})
