# SPDX-License-Identifier: MIT
"""Exercise the byline crop when its background blends into the page."""
from pathlib import Path
import sys
from unittest import TestCase

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from author_review import band_box


class AuthorBand(TestCase):
    def setUp(self):
        from PIL import Image

        self.px = 300 / 25.4
        self.x = round(16 * self.px)
        self.top = round(214.5 * self.px)
        self.end = round(234 * self.px)
        self.image = Image.new("L", (2000, 2980), 20)
        self.image.paste(255, (self.x, self.top - 1, self.x + 1606, self.top + 2))
        self.image.paste(255, (self.x, round(239 * self.px), self.x + 1606, round(239 * self.px) + 2))

    def frame(self, height=19.5, width=136, copies=1):
        from pypdf import PdfWriter
        from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject

        pt = 72 / 25.4
        page = PdfWriter().add_blank_page(width=168 * pt, height=252 * pt)
        page["/Resources"][NameObject("/Font")] = DictionaryObject()
        stream = DecodedStreamObject()
        # As in the printed issue, a top-down frame sits under a local transform.
        drawing = (f"q {pt} 0 0 -{pt} {16 * pt} {37.5 * pt} cm "
                   f"0 0 m {width} 0 l {width} {height} l 0 {height} l h f Q\n")
        stream.set_data(drawing.encode("ascii") * copies)
        page[NameObject("/Contents")] = stream
        return page

    def test_same_colour_ends_at_frame_before_footer(self):
        box = band_box(self.image, self.frame(), 277, "short")
        self.assertEqual(box, (self.x, self.top - 2, self.x + round(136 * self.px), self.end))

    def test_ambiguous_and_incorrect_frames_fail(self):
        for options in (dict(width=135), dict(copies=2), dict(height=17), dict(height=23)):
            with self.subTest(options=options), self.assertRaisesRegex(ValueError, "page 277"):
                band_box(self.image, self.frame(**options), 277, "short")
        self.image.putpixel((self.x + 5, self.end - 16), 255)
        with self.assertRaisesRegex(ValueError, "page 277"):
            band_box(self.image, self.frame(), 277, "short")

    def test_contrasting_paper_uses_the_rendered_height(self):
        self.image.paste(100, (self.x, self.top, self.x + 1606, self.end))
        self.assertEqual(band_box(self.image, None, 123, "short")[3], self.end)
        with self.assertRaisesRegex(ValueError, "page 123"):
            band_box(self.image, None, 123, "full")
