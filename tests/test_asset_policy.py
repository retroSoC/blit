# SPDX-License-Identifier: MIT
"""Exercise real staged blobs and revisions in throwaway repositories."""
from contextlib import chdir
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from unittest import TestCase
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import write_json
from check_asset_policy import EXCEPTIONS, check
from asset_records import kind
from asset_records import MIB


class Policy(TestCase):
    def setUp(self):
        tmp = TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.enterContext(chdir(tmp.name))
        self.enterContext(patch.dict(os.environ, GIT_CONFIG_GLOBAL=os.devnull,
                                     GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_COUNT="0"))
        self.git("init", "-q")
        self.add("history.jpg", b"old input")
        self.commit()
        self.start = self.git("rev-parse", "HEAD").strip()

    def git(self, *args):
        return subprocess.check_output(["git", "-c", "user.name=Trial",
                                        "-c", "user.email=local@example.invalid",
                                        *args], text=True)

    def add(self, name, data):
        p = Path(name)
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)
        self.git("add", "--", name)

    def commit(self):
        self.git("commit", "-qm", "test: exercise policy")

    def test_index_and_intermediate_commits(self):
        self.add("sample.txt", b"a"*(MIB+1))
        Path("sample.txt").write_text("different unstaged bytes")
        with self.assertRaisesRegex(ValueError, "1 MiB"):
            check()
        self.commit()
        self.git("rm", "-q", "--cached", "sample.txt")
        self.commit()
        with self.assertRaisesRegex(ValueError, "1 MiB"):
            check(self.start)
        self.assertEqual(check("HEAD")["files"], 0)

    def test_disguised_and_cached_files(self):
        for name, data in (("label.svg", b"\xff\xd8\xffphotograph"),
                           ("issues/998/assets/demo/first-party/demo.txt", b"test"),
                           ("issues/998/assets/demo/web/a.svg", b"<svg/>"),
                           ("preview.psd", b"pixels"), ("text.typ", b"%PDF-1.7"),
                           ("image.svg", b'<image href="data:image/png;' + b'base64,abc"/>')):
            self.add(name, data)
            with self.subTest(name=name), self.assertRaises(ValueError):
                check()
            self.git("rm", "-q", "--cached", name)

    def test_separate_approval_and_exact_hash(self):
        data = b"0" * (MIB+1)
        row = dict(path="timing.csv", sha256=sha256(data).hexdigest(),
                   reason="Original simulation input", reviewer="Fixture",
                   review_url="https://github.com/retroSoC/blit/pull/123", approved=False)
        Path(EXCEPTIONS).parent.mkdir()
        write_json(EXCEPTIONS, dict(schema_version=1, exceptions=[row]))
        self.git("add", EXCEPTIONS)
        with self.assertRaisesRegex(ValueError, "unreviewed"):
            check()
        row.update(approved=True)
        write_json(EXCEPTIONS, dict(schema_version=1, exceptions=[row]))
        self.git("add", EXCEPTIONS)
        check()
        self.commit()
        self.add("timing.csv", data)
        self.assertEqual(check()["files"], 1)
        self.commit()
        with self.assertRaisesRegex(ValueError, "pre-approved"):
            check(self.start)
        self.assertEqual(check("HEAD^")["files"], 1)
        self.add("timing.csv", data+b"1")
        with self.assertRaisesRegex(ValueError, "differs"):
            check()

    def test_metadata_and_external_source(self):
        path = Path("issues/998/credits.json")
        path.parent.mkdir(parents=True)
        row = dict(id="unknown", path="issues/998/assets/diagram.svg",
                   source_url="https://example.org", ownership="third-party")
        write_json(path, dict(schema_version=1, assets=[row]))
        self.git("add", str(path))
        with self.assertRaisesRegex(ValueError, "External"):
            check()
        legacy = dict(id="archived", path="issues/000/assets/photo.jpg", source_url="https://example.org")
        with self.assertRaisesRegex(ValueError, "pinned download"):
            kind(legacy)
        self.assertEqual(kind(legacy, historical=True), "original")
        row.update(path="issues/998/assets/demo/first-party/grid.png",
                   ownership="first-party", storage="github-release")
        write_json(path, dict(schema_version=1, assets=[row]))
        self.git("add", str(path))
        with self.assertRaisesRegex(ValueError, "public download"):
            check()
