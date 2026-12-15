# SPDX-License-Identifier: MIT
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import publish
from common import output_path


class PublicationTests(unittest.TestCase):
    def test_boundaries(self):
        for path in ("build/000/../x", "build/001", "build/000/private/x",
                     "build/000/pages", "build/000/candidates/version", "docs", "/tmp"):
            with self.subTest(path=path), self.assertRaises(ValueError):
                output_path("000", False, path)
        with self.assertRaises(ValueError):
            output_path("000", True, "build/000/public")
        self.assertEqual(output_path("000", True, "build/000/private/a"),
                         Path("build/000/private/a"))

    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(temp.name)
        self.out = Path("build/000")
        self.work = self.out / "stage"
        for folder, data in [(self.work, b"new"), (self.out, b"old")]:
            (folder / "pages").mkdir(parents=True)
            for name in ("blit-000.pdf", "pages/page-1.png", "build-info.json"):
                (folder / name).write_bytes(data)
        (self.out / "pages/page-9.png").write_bytes(b"stale")

    def test_locked_report_preserves_all_old_files_and_saves_new_set(self):
        original = publish.replace

        def simulate_lock(source, destination):
            if destination.name == "build-info.json":
                raise PermissionError("locked")
            original(source, destination)

        with patch.object(publish, "replace", side_effect=simulate_lock):
            alt = publish.install(self.work, self.out)
        for name in ("blit-000.pdf", "pages/page-1.png", "build-info.json"):
            self.assertEqual((self.out / name).read_bytes(), b"old")
            self.assertEqual((alt / name).read_bytes(), b"new")
        self.assertEqual((self.out / "pages/page-9.png").read_bytes(), b"stale")
        self.assertFalse(list(self.out.rglob("*.tmp")))

    def test_rollback_failure_keeps_a_recovery_copy(self):
        original = publish.replace

        def fail_twice(source, target):
            if target.name == "build-info.json" or ".previous" in source.parts:
                raise PermissionError("locked")
            original(source, target)

        with patch.object(publish, "replace", side_effect=fail_twice):
            with self.assertRaisesRegex(RuntimeError, "Rollback incomplete"):
                publish.install(self.work, self.out)
        saved, = self.out.glob("recovery-*")
        for name in ("blit-000.pdf", "pages/page-1.png", "build-info.json"):
            self.assertEqual((saved / name).read_bytes(), b"old")

    def test_concurrent_writer(self):
        with publish.writer(self.out):
            alternate = publish.install(self.work, self.out)
        self.assertNotEqual(alternate, self.out)
        self.assertEqual((alternate / "blit-000.pdf").read_bytes(), b"new")
        self.assertEqual((self.out / "blit-000.pdf").read_bytes(), b"old")

    def test_success_removes_only_managed_stale_pages(self):
        other = self.out / "private"
        other.mkdir()
        (other / "proof.pdf").write_bytes(b"restricted")
        self.assertEqual(publish.install(self.work, self.out), self.out)
        self.assertFalse((self.out / "pages/page-9.png").exists())
        self.assertEqual((other / "proof.pdf").read_bytes(), b"restricted")
