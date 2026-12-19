# SPDX-License-Identifier: MIT
import os
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import digest
from package_proof import public_report, stage
from verify import names


class Delivery(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(temp.name)
        self.out = Path("build/000")
        self.target = self.out / "delivery/run"
        self.info = dict(issue="000", edition="public", pages=130, expected_pages=130, revision="b"*40,
                         dirty=False, typst="0.15.1", python="3.13", typst_sha256="hash",
                         pypdf="6", pillow="12", timestamp=0, timestamp_source="commit",
                         commands=["private path"], fonts=[], warnings=[], pdf_sha256="test", outputs={})
        for name in names("000", self.info["pages"]) + ["review/report.pdf", "private/photo.png", "pages/extra.png"]:
            file = self.out / name
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(name.encode())
        self.info["outputs"] = {p: digest(self.out / p) for p in names("000", self.info["pages"])}
        env = patch.dict(os.environ, {}, clear=True)
        env.start()
        self.addCleanup(env.stop)

    def test_allowlist_and_redaction(self):
        with patch("package_proof.verify", return_value=(self.info, [])):
            stage("000", self.out, self.target)
            with self.assertRaises(FileExistsError):
                stage("000", self.out, self.target)
        allowed = set(names("000", self.info["pages"])) | {"build-info.json"}
        self.assertEqual(len(allowed), 197)
        self.assertEqual(allowed, {p.relative_to(self.target).as_posix()
                                   for p in self.target.rglob("*") if p.is_file()})
        self.assertNotIn("private", (self.target / "build-info.json").read_text())

    def test_stale_sha_and_race(self):
        with patch.dict(os.environ, {"GITHUB_ACTIONS":"true","GITHUB_SHA":"a"*40}):
            with self.assertRaises(ValueError):
                public_report(self.info)
        with patch("package_proof.verify", return_value=(self.info, [])):
            (self.out / "blit-000.pdf").write_bytes(b"swapped")
            with self.assertRaisesRegex(ValueError, "changed during"):
                stage("000", self.out, self.target)
