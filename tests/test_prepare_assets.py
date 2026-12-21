# SPDX-License-Identifier: MIT
import os
import json
from contextlib import chdir
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import digest, read_json, write_json
from prepare_assets import import_release, draft, inspect_batch, inspect_image, prepare, validate_stage
from archive_assets import archive
from fetch_assets import fetch, make_window
from PIL import Image, PngImagePlugin


class RasterPreflight(TestCase):
    def test_jpeg_and_animated_png(self):
        with TemporaryDirectory() as folder:
            first = Image.new("RGB", (12, 8), "green")
            jpg = Path(folder).resolve() / "still.jpg"
            first.save(jpg)
            self.assertEqual(inspect_image(jpg)["sha256"], digest(jpg))
            png = jpg.with_suffix(".png")
            first.save(png, save_all=True, append_images=[Image.new("RGB", first.size, "blue")])
            with self.assertRaisesRegex(ValueError, "single frame"):
                inspect_image(png)


class PublicationBatch(TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        (self.root / "repo").mkdir()
        self.enterContext(chdir(self.root / "repo"))
        self.folder = Path("exports")
        self.folder.mkdir()
        self.source = self.folder / "batch.json"
        self.rows = []
        self.credits = Path("issues/998/credits.json")
        self.credits.parent.mkdir(parents=True)
        for key, color in [("left", "green"), ("right", "purple")]:
            Image.new("RGB", (72, 43), color).save(self.folder / (key+".png"))
            self.rows.append(dict(id=key, file=key+".png", section="demo", creator="Blit",
                                  title="Test pattern", credit_text="Blit", modifications="None",
                                  accessed="2026-12-16", license="CC-BY-4.0",
                                  license_url="https://creativecommons.org/licenses/by/4.0/",
                                  used_in=["test"], rights_status="cleared", repository_and_pdf=True))
        write_json(self.source, dict(schema_version=1, assets=self.rows))

    def stage(self, version):
        return Path(prepare("998", version, self.folder)["directory"])

    def test_increment_restoration_and_unchanged_content(self):
        first = self.stage("1.0.0")
        records = read_json(first / "credits.json")
        write_json(self.credits, records)
        self.assertEqual(prepare("998", "1.0.1", self.folder)["changed"], [])
        Image.new("RGB", (75, 40), "yellow").save(self.folder / "right.png")
        second = self.stage("1.0.1")
        updated = read_json(second / "credits.json")["assets"]
        self.assertEqual(updated[0], records["assets"][0])
        self.assertNotEqual(updated[1]["sha256"], records["assets"][1]["sha256"])
        self.assertEqual(len(list((second / "upload").iterdir())), 2)
        with self.assertRaisesRegex(ValueError, "Preserve"):
            self.stage("1.0.1")
        with patch("fetch_assets.download",
                   side_effect=lambda url: (first / "upload" / url.split("/")[-1]).open("rb")):
            fetch("998")
        saved = self.root / "backup"
        self.assertEqual(archive("998", saved)["files"], 2)
        with self.assertRaisesRegex(ValueError, "Preserve"):
            archive("998", saved)
        with self.assertRaisesRegex(ValueError, "independent"):
            archive("998", "build/local")
        path = Path(records["assets"][0]["path"])
        path.unlink()
        with patch("fetch_assets.download") as network:
            fetch("998", cache=saved, offline=True)
            network.assert_not_called()
        self.assertEqual(digest(path), records["assets"][0]["sha256"])

    def test_archive_rebuilds_photo_windows_offline(self):
        from hashlib import sha256

        photo = self.credits.parent / "assets/demo/web/sample.png"
        photo.parent.mkdir(parents=True)
        photo.write_bytes((self.folder / "left.png").read_bytes())
        view = dict(basis=72, box=[0, 0, 12, 12], outline="M0 0 L12 0 L12 12 Z")
        record = dict(id="sample", path=photo.as_posix(), sha256=digest(photo),
                      rights_status="cleared", repository_and_pdf=True,
                      source_url="https://commons.wikimedia.org/wiki/File:Sample.png",
                      download_url="https://upload.wikimedia.org/test/sample.png",
                      dimensions=[72, 43], views={"clip": view})
        view["sha256"] = sha256(make_window(photo, record, view)).hexdigest()
        write_json(self.credits, dict(schema_version=1, assets=[record]))
        saved = self.root / "backup"
        with patch("fetch_assets.download") as network:
            fetch("998", offline=True)
            self.assertEqual(archive("998", saved)["files"], 1)
            network.assert_not_called()
        self.assertEqual(digest(saved / photo.with_name("view-clip.svg")), view["sha256"])

    def test_metadata_format_and_unreviewed_fields(self):
        for key, bad in (("rights_status", "pending"), ("file", "../left.png"),
                         ("repository_and_pdf", False), ("internal_notes", "private")):
            with self.subTest(key=key), self.assertRaises(ValueError):
                write_json(self.source, dict(schema_version=1, assets=[self.rows[0] | {key: bad}]))
                inspect_batch(self.folder)
        write_json(self.source, dict(schema_version=1, assets=self.rows))
        path = self.folder / "left.png"
        image = Image.new("RGB", (8, 8))
        image.save(path, format="JPEG")
        with self.assertRaisesRegex(ValueError, "format"):
            inspect_batch(self.folder)
        meta = PngImagePlugin.PngInfo()
        meta.add_text("GPS", "private")
        image.save(path, pnginfo=meta)
        with self.assertRaisesRegex(ValueError, "metadata"):
            inspect_batch(self.folder)
        exif = Image.Exif()
        exif[42033] = "camera serial"
        image.save(path, exif=exif)
        with self.assertRaisesRegex(ValueError, "metadata"):
            inspect_batch(self.folder)

    def test_upload_fails_closed_without_writes(self):
        stage = self.stage("1.0.0")
        with patch.dict(os.environ, {"CI":"true"}), patch("prepare_assets.gh") as github:
            with self.assertRaisesRegex(ValueError, "local"):
                draft("998", "1.0.0")
            github.assert_not_called()
        with patch.dict(os.environ, {}, clear=True), patch("prepare_assets.gh", return_value="{}") as gh:
            with self.assertRaisesRegex(ValueError, "immutable"):
                draft("998", "1.0.0")
            self.assertEqual(gh.call_count, 1)
        extra = stage / "upload/unreviewed.txt"
        extra.write_text("do not upload")
        with self.assertRaisesRegex(ValueError, "Unexpected"):
            validate_stage("998", "issue-998-assets-v1.0.0", stage)
        extra.unlink()
        (stage / "upload/manifest.json").write_text("{}")
        with self.assertRaisesRegex(ValueError, "manifest changed"):
            validate_stage("998", "issue-998-assets-v1.0.0", stage)

    def test_import_matches_public_manifest_without_rewriting_credits(self):
        from io import BytesIO
        stage = self.stage("1.0.0")
        source = (stage / "upload/manifest.json").read_bytes()
        with patch("prepare_assets.download", side_effect=[BytesIO(b"{}"), BytesIO(source)]):
            with self.assertRaisesRegex(ValueError, "differs"):
                import_release("998", "1.0.0")
            output = import_release("998", "1.0.0")["output"]
        self.assertFalse(self.credits.exists())
        self.assertEqual(read_json(output), read_json(stage / "credits.json"))

    def test_immutable_batch_name_and_changed_license(self):
        one = self.stage("1.0.0")
        write_json(self.credits, read_json(one / "credits.json"))
        with self.assertRaisesRegex(ValueError, "PATCH"):
            self.stage("1.0.2")
        self.rows[0]["creator"] = "Changed author"
        write_json(self.source, dict(schema_version=1, assets=self.rows))
        with self.assertRaisesRegex(ValueError, "original asset"):
            self.stage("1.0.1")

    def test_reject_incomplete_remote_batch(self):
        self.stage("1.0.0")
        incomplete = dict(isDraft=True, tagName="issue-998-assets-v1.0.0", assets=[])
        with patch.dict(os.environ, {}, clear=True), patch("prepare_assets.gh",
                side_effect=['{"enabled":true}', "a"*40, "draft", json.dumps(incomplete)]) as gh:
            with self.assertRaisesRegex(ValueError, "Draft verification"):
                draft("998", "1.0.0")
            self.assertEqual(gh.call_count, 4)

    def test_draft_only_and_check_remote_digests(self):
        stage = self.stage("1.0.0")
        response = dict(isDraft=True, tagName="issue-998-assets-v1.0.0",
                        assets=[dict(name=p.name, digest="sha256:"+digest(p))
                                for p in (stage / "upload").iterdir()])
        with patch.dict(os.environ, {}, clear=True), patch("prepare_assets.gh",
                side_effect=['{"enabled":true}', "a"*40, "draft", json.dumps(response)]) as gh:
            self.assertEqual(draft("998", "1.0.0")["url"], "draft")
            self.assertIn("--draft", gh.call_args_list[2].args)
            self.assertEqual(gh.call_count, 4)
            self.assertNotIn("publish", str(gh.call_args_list))
