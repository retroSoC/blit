# SPDX-License-Identifier: MIT
from pathlib import Path
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from compare import differences
from PIL import Image


class Comparison(unittest.TestCase):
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
