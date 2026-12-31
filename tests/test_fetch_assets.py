# SPDX-License-Identifier: MIT
"""Exercise the separate photo cache without network calls."""
from contextlib import chdir
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch
from urllib.error import HTTPError

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import read_json, write_json
from fetch_assets import download, fetch
from structure import check_plan


class WebInputs(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.enterContext(chdir(directory.name))
        self.credits = Path("issues/000/credits.json")
        self.credits.parent.mkdir(parents=True)
        self.path = self.credits.parent / "assets/feature/web/photo.jpg"
        self.record = dict(id="photo", path=self.path.as_posix(), sha256=sha256(b"pinned").hexdigest(),
                           rights_status="cleared", repository_and_pdf=True,
                           source_url="https://commons.wikimedia.org/wiki/File:Example.jpg",
                           download_url="https://upload.wikimedia.org/example.jpg")
        write_json(self.credits, {"assets": [self.record]})

    def test_verified_cache_and_bad_responses(self):
        with patch("fetch_assets.download", side_effect=[BytesIO(b"unexpected"), BytesIO(b"pinned")]) as get:
            with self.assertRaisesRegex(ValueError, "Missing pinned cache"):
                fetch("000", offline=True)
            get.assert_not_called()
            with self.assertRaisesRegex(ValueError, "Unexpected web file"):
                fetch("000")
            self.assertFalse(self.path.exists())
            self.assertEqual(fetch("000")["fetched"], ["photo"])
            self.assertEqual(fetch("000")["cached"], ["photo"])
            from_cache = Path("cache").resolve()
            (from_cache / self.path.parent).mkdir(parents=True)
            self.path.rename(from_cache / self.path)
            fetch("000", cache=from_cache, offline=True)
            self.assertEqual(self.path.read_bytes(), b"pinned")
            self.path.write_bytes(b"user edits")
            with self.assertRaisesRegex(ValueError, "Checksum mismatch"):
                fetch("000")
            self.assertEqual(self.path.read_bytes(), b"user edits")
            self.assertEqual(get.call_count, 2)

    def test_throttled_download_keeps_the_pin_and_reports_http_status(self):
        url = self.record["download_url"]
        busy = HTTPError(url, 429, "Busy", {"Retry-After": "65"}, None)
        with patch("fetch_assets.time.sleep") as sleep, patch(
                "fetch_assets.download", side_effect=[busy, BytesIO(b"pinned")]):
            fetch("000")
            sleep.assert_called_once_with(65)
            self.assertEqual(self.path.read_bytes(), b"pinned")
        self.path.unlink()
        later = HTTPError(url, 503, "Unavailable", {"Retry-After": "300"}, None)
        with patch("fetch_assets.time.sleep") as sleep, patch("fetch_assets.download", side_effect=later):
            with self.assertRaisesRegex(ValueError, "HTTP 503"):
                fetch("000")
            sleep.assert_not_called()
            self.assertFalse(self.path.exists())

    def test_space_only_uncached_historical_thumbnails(self):
        prefix = "https://upload.wikimedia.org/wikipedia/commons/thumb/"
        rows = [self.record | dict(id=name, download_url=prefix + name + ".jpg",
                                  path=self.path.with_name(name + ".jpg").as_posix())
                for name in ("one", "two")]
        write_json(self.credits, {"assets": rows})
        with patch("fetch_assets.time.monotonic", return_value=100), patch("fetch_assets.time.sleep") as sleep, \
                patch("fetch_assets.download", side_effect=[BytesIO(b"pinned"), BytesIO(b"pinned")]):
            fetch("000", historical=True)
            fetch("000", historical=True, offline=True)
            sleep.assert_called_once_with(22)

    def test_reject_unapproved_inputs_before_io(self):
        with patch("fetch_assets.download") as get:
            for change in (dict(edition="private"), dict(rights_status="unresolved"),
                           dict(repository_and_pdf=False), dict(path="issues/000/assets/feature/photo.jpg"),
                           dict(path="issues/000/assets/web/../photo.jpg")):
                with self.subTest(change=change):
                    write_json(self.credits, {"assets": [self.record | change]})
                    with self.assertRaises(ValueError):
                        fetch("000")
            get.assert_not_called()
        for url in ("http://upload.wikimedia.org/test.jpg", "https://example.org/test.jpg"):
            with self.assertRaisesRegex(ValueError, "Unsupported"):
                download(url)


class InsertPlan(unittest.TestCase):
    def test_profiles_stay_paired_and_outside_the_index(self):
        for name in ("spacemit", "xuantie", "espressif"):
            for change in (dict(in_toc=True), dict(pages=1), dict(id="unknown")):
                with self.subTest(profile=name, change=change):
                    issue = read_json("issues/000/issue.json")
                    next(row for row in issue["articles"] if row["id"] == name).update(change)
                    with self.assertRaisesRegex(ValueError, "brand spread|processor profiles"):
                        check_plan(issue)
