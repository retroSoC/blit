# SPDX-License-Identifier: MIT
"""Exercise the commercial insert rules without network or vendor fixtures."""
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch
from urllib.request import Request

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from asset_records import PROFILE_MEDIA, check_download, origin, WEB_LIMIT
from common import read_json
from fetch_assets import AssetRedirect, brief_figure, install
from structure import check_plan


def sample_brief():
    from pypdf import PdfWriter
    from pypdf.generic import DecodedStreamObject, DictionaryObject, NameObject, NumberObject

    writer = PdfWriter()
    for _ in range(3):
        page = writer.add_blank_page(width=20, height=20)
    obj = DecodedStreamObject()
    obj.set_data(bytes([10, 30, 50, 1, 2, 3]))
    obj.update({NameObject("/Type"): NameObject("/XObject"),
                NameObject("/Subtype"): NameObject("/Image"),
                NameObject("/Width"): NumberObject(2),
                NameObject("/Height"): NumberObject(1),
                NameObject("/ColorSpace"): NameObject("/DeviceRGB"),
                NameObject("/BitsPerComponent"): NumberObject(8)})
    page["/Resources"][NameObject("/XObject")] = DictionaryObject(
        {NameObject("/X1"): writer._add_object(obj)})
    result = BytesIO()
    writer.write(result)
    return result.getvalue()


class Commercial(TestCase):
    def setUp(self):
        assets = read_json(ROOT / "issues/000/credits.json")["assets"]
        self.media = {a["id"]: a for a in assets if a.get("download_url") in PROFILE_MEDIA}

    def test_only_the_six_cleared_resources(self):
        self.assertEqual(len(self.media), 6)
        for item in self.media.values():
            self.assertEqual(check_download("000", item), WEB_LIMIT)
            url = item["download_url"]
            for other in (url + "?file=unreviewed", url + ".old", url.replace("https:", "http:")):
                with self.assertRaises(ValueError):
                    origin(other)
            with self.assertRaises(ValueError):
                AssetRedirect().redirect_request(Request(url), None, 302, "", {}, url)
            for change in (dict(permission=""), dict(id="unrelated"), dict(dimensions=[0, 0]),
                           dict(rights_status="pending"), dict(repository_and_pdf=False)):
                with self.assertRaises(ValueError):
                    check_download("000", item | change)

    def test_brief_requires_the_correct_page_object_and_source_hash(self):
        item = self.media["k3-architecture"]
        for change in (dict(page=2), dict(object="/X2"), dict(pdf_sha256="bad")):
            with self.assertRaises(ValueError):
                check_download("000", item | dict(extract=item["extract"] | change))
        with patch("pypdf.PdfReader") as reader:
            with self.assertRaisesRegex(ValueError, "source brief"):
                brief_figure(BytesIO(b"unapproved"), item)
            reader.assert_not_called()

    def test_only_original_image_pixels_and_no_cached_brief(self):
        from PIL import Image
        payload = sample_brief()
        record = self.media["v100-architecture"]
        data = record | dict(extract=record["extract"] | dict(pdf_sha256=sha256(payload).hexdigest()))
        with self.assertRaisesRegex(ValueError, "Wrong image"):
            brief_figure(BytesIO(payload), data)
        data["dimensions"] = [2, 1]
        blob = brief_figure(BytesIO(payload), data).getvalue()
        with Image.open(BytesIO(blob)) as image:
            self.assertEqual(image.format, "PNG")
            self.assertEqual(image.convert("RGB").tobytes(), bytes([10, 30, 50, 1, 2, 3]))
        with TemporaryDirectory() as directory:
            target = Path(directory) / "result.png"
            with self.assertRaisesRegex(ValueError, "Unexpected web file"):
                install(BytesIO(blob), target, data, WEB_LIMIT)
            self.assertEqual(list(target.parent.iterdir()), [])
            data.update(size_bytes=len(blob), sha256=sha256(blob).hexdigest())
            install(BytesIO(blob), target, data, WEB_LIMIT)
            self.assertEqual(list(target.parent.iterdir()), [target])
            self.assertEqual(target.read_bytes(), blob)

    def test_even_budget_and_back_matter(self):
        issue = read_json(ROOT / "issues/000/issue.json")
        check_plan(issue)
        profiles = [r for r in issue["articles"] if r["template"] == "brand-insert"]
        self.assertEqual([(r["id"], r["page"], r["pages"], r["in_toc"]) for r in profiles],
                         [("spacemit", 118, 4, False), ("xuantie", 122, 4, False),
                          ("espressif", 126, 4, False)])
        self.assertEqual([r["page"] for r in issue["articles"][-2:]], [146, 148])
        profiles[0]["pages"] = 3
        with self.assertRaisesRegex(ValueError, "brand spread"):
            check_plan(issue)
