# SPDX-License-Identifier: MIT
from pathlib import Path
import subprocess
import sys
import tempfile
from threading import Barrier
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from compare import differences, rasterize_pair
from PIL import Image


class Comparison(unittest.TestCase):
    def proof(self, folder, name):
        directory = folder / name
        directory.mkdir()
        doc = dict(title="Proof", pages=[{}, {}, {"links": [name]}])
        return directory / "comparison.pdf", doc, ["font"]

    def test_concurrent_converters_keep_separate_outputs_and_base_order(self):
        results = []
        with tempfile.TemporaryDirectory() as tmp:
            for jobs in (1, 2):
                folder = Path(tmp) / str(jobs)
                folder.mkdir()
                sides = [self.proof(folder, name) for name in ("base", "candidate")]
                both = Barrier(jobs, timeout=10)

                def convert(command, *, cwd, **options):
                    self.assertEqual(command[-2:], [str(cwd / "comparison.pdf"), str(cwd / "page")])
                    self.assertTrue(options["check"])
                    both.wait()
                    image = Image.new("RGB", (32, 32), "white")
                    for n in (3, 1, 2):
                        if n == 2 and cwd.name == "candidate":
                            image.putpixel((4, 5), (254, 255, 255))
                        image.save(cwd / f"page-{n}.png")

                with patch("compare.subprocess.run", side_effect=convert):
                    prior, current = rasterize_pair("pdftoppm", *sides, jobs)
                for side, name in ((prior, "base"), (current, "candidate")):
                    self.assertEqual(side[1], [folder / name / f"page-{i}.png" for i in (1, 2, 3)])
                results.append(differences(prior, current, folder))
        self.assertEqual(*results)
        self.assertEqual(results[0]["changed_pages"]["2"]["pixels"], [4, 5, 5, 6])
        self.assertTrue(results[0]["changed_pages"]["3"]["links"])

    def test_one_failed_or_incomplete_side_never_yields_a_comparison(self):
        for jobs in (1, 2):
            for bad in ("base", "candidate"):
                with self.subTest(jobs=jobs, bad=bad), tempfile.TemporaryDirectory() as tmp:
                    sides = [self.proof(Path(tmp), name) for name in ("base", "candidate")]

                    def convert(command, *, cwd, **options):
                        if cwd.name == bad:
                            raise subprocess.CalledProcessError(1, command)
                        for n in range(1, 4):
                            (cwd / f"page-{n}.png").touch()

                    with patch("compare.subprocess.run", side_effect=convert):
                        with self.assertRaises(subprocess.CalledProcessError):
                            rasterize_pair("pdftoppm", *sides, jobs)
                    with patch("compare.subprocess.run"):
                        with self.assertRaisesRegex(ValueError, "counts disagree"):
                            rasterize_pair("pdftoppm", *sides, jobs)

    def test_one_pixel_even_spread_and_invisible_link_change(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            a, b = folder / "a.png", folder / "b.png"
            image = Image.new("RGB", (32, 32), "white")
            image.save(a)
            image.putpixel((4, 5), (254, 255, 255))
            image.save(b)
            def side(images, last):
                return (dict(title="Proof", pages=[{}, {}, {"links": [last]}]), images, ["font"])
            source = side([a, a, a], "safe")
            self.assertTrue(differences(source, source, folder)["equivalent"])
            result = differences(source, side([a, b, a], "changed"), folder)
            self.assertFalse(result["equivalent"])
            self.assertEqual(result["spreads"], ["02-03"])
            self.assertEqual(result["changed_pages"]["2"]["pixels"], [4, 5, 5, 6])
            self.assertTrue(result["changed_pages"]["3"]["links"])
            for stem in ("detail", "difference"):
                self.assertTrue((folder / f"{stem}-2.png").is_file())
