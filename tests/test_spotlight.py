# SPDX-License-Identifier: MIT
"""Exercise the R1 edition and the first-party SVG boundary without private files."""
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from asset_records import check_download
from common import read_json
from fetch_assets import install
from pdfcheck import planned_links
from prepare_assets import inspect_image
from structure import check_plan


class FeatureInputs(TestCase):
    def test_approved_ics55_originals(self):
        assets = read_json("issues/000/credits.json")["assets"]
        pair = {a["id"]: a for a in assets if "ics55" in a["used_in"]}
        self.assertEqual(set(pair), {"ics55-hero", "ics55-overview"})
        for key, asset in pair.items():
            with self.subTest(name=key):
                check_download("000", asset)
                self.assertEqual(asset["release_tag"], "issue-000-assets-v1.0.4")
                self.assertEqual(asset["creator"], "Yuyang Miao / ECOS Team")
                self.assertEqual(asset["credit_text"], asset["creator"])
                self.assertIn("credits", asset["used_in"])
                props = inspect_image(Path(asset["path"]).resolve())
                self.assertEqual(props["sha256"], asset["sha256"])
                self.assertEqual((props["width"], props["height"]),
                                 (asset["pixel_width"], asset["pixel_height"]))

    def test_project_group(self):
        issue = read_json("issues/000/issue.json")
        rows = issue["articles"]
        projects = [a for a in rows if a.get("toc_group") == "projects"]
        self.assertEqual([(p["id"], p["page"], p["pages"]) for p in projects],
                         [("ecc", 42, 12), ("studio", 54, 6), ("factory", 60, 10), ("ics55", 70, 2), ("retrosoc", 72, 36), ("osoc", 108, 6)])
        self.assertEqual(projects[3]["title"], "ICsprout 55nm Open Source PDK")
        check_plan(issue)
        for row, key, value in [(projects[0], "author", "hao-li"), (projects[0], "pages", 10),
                                (projects[1], "author", "hao-li"), (projects[1], "pages", 4),
                                (projects[2], "author", "hao-li"), (projects[2], "pages", 4),
                                (projects[3], "toc_group", "extra"),
                                (projects[4], "section", "Product Spotlight"),
                                (projects[4], "in_toc", False),
                                (projects[5], "author", "yuchi-miao"),
                                (projects[5], "in_toc", False)]:
            old = row[key]
            row[key] = value
            with self.subTest(field=key), self.assertRaises(ValueError):
                check_plan(issue)
            row[key] = old

    def test_approved_release_is_bound_to_the_spotlight(self):
        issue = read_json("issues/000/issue.json")
        assets = read_json("issues/000/credits.json")["assets"]
        vectors = [a for a in assets if a.get("release_tag") == "issue-000-assets-v1.0.1"]
        self.assertEqual(len(vectors), 38)
        self.assertEqual(len({a["sha256"] for a in vectors}), 38)
        self.assertTrue(all(a["path"].endswith(".svg") and "retrosoc" in a["used_in"]
                            for a in vectors))
        self.assertEqual(planned_links(issue), [34, 4, 6, 8, 12, 28, 34, 42, 54, 60, 70, 72, 108, 72, 78, 90, 96, 104, 106, 116, 121, 129, 137, 145, 153, 163, 169, 199])
        self.assertEqual(issue["articles"][-1]["page"], issue["expected_pages"])


class VectorInput(TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.path = Path(tmp.name).resolve() / "plate.svg"
        self.shell = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 9" width="16pt" height="9pt">{}</svg>'

    def test_passive_fragments_and_download(self):
        # Empty definitions exercise the export grammar without adding magazine artwork.
        data = self.shell.format('<defs><symbol id="g"/></defs><use href="#g"/>').encode()
        info = dict(size_bytes=len(data), sha256=sha256(data).hexdigest(), id="vector")
        install(BytesIO(data), self.path, info, len(data))
        self.assertEqual(inspect_image(self.path)["sha256"], info["sha256"])
        with self.assertRaises(ValueError):
            check_download("000", dict(id="web", path="issues/000/assets/article/web/plate.svg",
                source_url="https://upload.wikimedia.org/test", rights_status="cleared",
                download_url="https://upload.wikimedia.org/test.svg", repository_and_pdf=True,
                sha256=info["sha256"]))

    def test_a_matching_digest_cannot_install_active_or_raster_content(self):
        for xml in ('<image href="data:image/png;base64,AA=="/>', '<script/>', '<svg/>',
                    '<foreignObject/>', '<style/>', '<g onclick="x"/>', '<use href="#missing"/>',
                    '<use href="https://example.org/file.svg#image"/>', '<path fill="url(file)"/>'):
            data = self.shell.format(xml).encode()
            info = dict(size_bytes=len(data), sha256=sha256(data).hexdigest(), id="vector")
            with self.subTest(xml=xml), self.assertRaises(ValueError):
                install(BytesIO(data), self.path, info, len(data))
            self.assertFalse(self.path.exists())

    def test_wrong_type_and_invalid_viewport(self):
        base = self.shell.format("")
        for xml in ("PNG", "<!DOCTYPE svg>" + base, base.replace("16pt", "0"),
                    base.replace("0 0 16 9", "0 0 1 nan"), base.replace("9pt", "auto")):
            self.path.write_text(xml, encoding="utf8")
            with self.subTest(xml=xml), self.assertRaises(ValueError):
                inspect_image(self.path)
