# SPDX-License-Identifier: MIT
"""Exercise release downloads without using a network connection."""
from contextlib import chdir
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch
from urllib.request import Request

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from asset_records import FIRST_LIMIT, RELEASES, check_download
from common import write_json
from fetch_assets import AssetRedirect, fetch


def release(data):
    tag = "issue-998-assets-v1.0.0"
    return dict(id="chip", title="Synthetic chip", ownership="first-party",
                storage="github-release", release_tag=tag,
                source_url=f"{RELEASES}/tag/{tag}", creator="Blit", credit_text="Blit",
                download_url=f"{RELEASES}/download/{tag}/chip.png", accessed="2026-12-16",
                license="CC-BY-4.0", license_url="https://creativecommons.org/licenses/by/4.0/",
                modifications="None", repository_and_pdf=True, rights_status="cleared",
                path="issues/998/assets/lab/first-party/chip.png", used_in=["lab"],
                size_bytes=len(data), sha256=sha256(data).hexdigest())


class ReleaseDownload(TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.enterContext(chdir(tmp.name))
        self.data = b"blit" * 75000
        self.record = release(self.data)
        self.path = Path(self.record["path"])
        self.manifest = Path("issues/998/credits.json")
        self.manifest.parent.mkdir(parents=True)
        write_json(self.manifest, dict(assets=[self.record]))

    def test_dry_check_offline_and_reuse(self):
        with patch("fetch_assets.download", return_value=BytesIO(self.data)) as get:
            for flag in ("check", "offline"):
                with self.assertRaisesRegex(ValueError, "Missing"):
                    fetch("998", **{flag: True})
            get.assert_not_called()
            self.assertFalse(self.path.parent.exists())
            self.assertEqual(fetch("998")["fetched"], ["chip"])
            self.assertEqual(fetch("998", check=True)["cached"], ["chip"])
            self.assertEqual(fetch("998", offline=True)["cached"], ["chip"])
            self.path.write_bytes(b"keep this")
            with self.assertRaisesRegex(ValueError, "Checksum"):
                fetch("998")
            self.assertEqual(self.path.read_bytes(), b"keep this")
            get.assert_called_once_with(self.record["download_url"])

    def test_short_large_and_corrupt_downloads_leave_no_files(self):
        for data in (b"short", self.data+b"!", b"?"*len(self.data)):
            with patch("fetch_assets.download", return_value=BytesIO(data)):
                with self.assertRaises(ValueError):
                    fetch("998")
                self.assertEqual(list(self.path.parent.iterdir()), [])

    def test_bad_records_fail_before_downloading(self):
        url = self.record["download_url"]
        changes = [dict(download_url=url.replace("blit-assets", "wrong")),
                   dict(download_url=url+"?file=chip.png"), dict(release_tag="latest"),
                   dict(download_url=url.replace("chip.png", "other.png")),
                   dict(ownership="third-party"), dict(repository_and_pdf=False),
                   dict(edition="private"), dict(size_bytes=FIRST_LIMIT+1), dict(size_bytes=0),
                   dict(sha256="unknown"), dict(used_in=[]), dict(creator=" "),
                   dict(release_tag="issue-001-assets-v1.0.0"), dict(source_url=url),
                   dict(path="issues/998/assets/../first-party/chip.png")]
        with patch("fetch_assets.download") as get:
            for extra in changes:
                with self.subTest(extra=extra), self.assertRaises(ValueError):
                    write_json(self.manifest, dict(assets=[self.record | extra]))
                    fetch("998")
            get.assert_not_called()
        self.assertEqual(check_download("998", self.record), len(self.data))

    def test_large_streaming_input_and_offline_rejection(self):
        # First-party exports may exceed the 16 MiB third-party cap.
        payload = b"x" * (16 * 1024 * 1024 + 1)
        record = release(payload)
        write_json(self.manifest, dict(assets=[record]))

        class Chunked(BytesIO):
            def read(self, n=-1):
                if not 0 < n <= 128 * 1024:
                    raise AssertionError("Read the attachment in bounded chunks")
                return super().read(n)

        with patch("fetch_assets.download", return_value=Chunked(payload)):
            self.assertEqual(fetch("998")["fetched"], ["chip"])
        self.assertEqual(self.path.stat().st_size, len(payload))
        self.path.unlink()
        with patch("fetch_assets.download") as remote:
            with self.assertRaisesRegex(ValueError, "Missing pinned cache"):
                fetch("998", offline=True)
            remote.assert_not_called()

    def test_one_anonymous_github_redirect_only(self):
        cdn = "https://release-assets.githubusercontent.com/path?signature=example"
        first = Request(self.record["download_url"], headers={"Authorization": "test"})
        redirect = AssetRedirect().redirect_request
        next_request = redirect(first, None, 302, "", {}, cdn)
        self.assertEqual(next_request.full_url, cdn)
        self.assertFalse(next_request.has_header("Authorization"))
        for source, dest in [(first, cdn.replace("https:", "http:")), (first, cdn+"#redirect"),
                             (first, "https://unexpected.example/file"), (next_request, cdn),
                             (Request("https://upload.wikimedia.org/file"), cdn)]:
            with self.assertRaises(ValueError):
                redirect(source, None, 302, "", {}, dest)
