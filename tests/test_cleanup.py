# SPDX-License-Identifier: MIT
"""Exercise retention only inside disposable directories."""
from contextlib import chdir
import json
import os
from pathlib import Path
import sys
import tempfile
import time
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from cleanup import AGE, ENABLE, ROOT, cleanup, names
from common import digest, write_json
from publish import writer


class Retention(unittest.TestCase):
    def setUp(self):
        self.enterContext(chdir(Path(self.enterContext(tempfile.TemporaryDirectory())).resolve()))
        ROOT.mkdir(parents=True)
        self.old = time.time() - AGE - 1000
        ENABLE.touch()
        self.age(ENABLE, -10)
        self.batches = [self.proof(ROOT / "runs" / str(i), i) for i in range(4)]

    def age(self, path, seconds=0):
        stamp = self.old + seconds
        os.utime(path, (stamp, stamp))

    def proof(self, folder, offset=0, number="000"):
        files = {}
        for name in names(number, 3):
            path = folder / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"render")
            self.age(path)
            files[name] = digest(path)
        report = folder / "build-info.json"
        write_json(report, dict(issue=number, pages=3, outputs=files, pdf_sha256=files[f"blit-{number}.pdf"]))
        (folder / ".writer.lock").touch()
        self.age(report, offset)
        self.age(folder)
        return folder

    def test_preview_apply_and_repeat(self):
        extra = self.batches[0] / "note.png"
        extra.touch()
        self.age(extra.parent)
        for kind in ("review", "private", "candidates"):
            self.proof(ROOT / kind / "old")
        self.assertEqual(cleanup()["files"], 12)
        self.assertFalse((ROOT / "cleanup.jsonl").exists())
        self.assertEqual(cleanup(True)["files"], 12)
        self.assertEqual(cleanup(True)["files"], 0)
        self.assertTrue(extra.exists())
        for i, batch in enumerate(self.batches):
            self.assertEqual((batch / "blit-000.pdf").exists(), i >= 2)
            self.assertTrue((batch / "build-info.json").is_file())
        self.assertEqual(len((ROOT / "cleanup.jsonl").read_text().splitlines()), 12)

    def test_disabled_preexisting_and_recent(self):
        ENABLE.unlink()
        self.assertFalse(cleanup(True)["enabled"])
        ENABLE.touch()
        self.assertEqual(cleanup(True)["files"], 0)
        self.age(ENABLE, -10)
        (self.batches[0] / "overview.png").touch()
        (self.batches[1] / ".keep").touch()
        self.age(self.batches[1])
        self.assertEqual(cleanup(True)["files"], 0)

    def test_modified_or_busy_proof_is_preserved(self):
        pdf = self.batches[0] / "blit-000.pdf"
        pdf.write_bytes(b"other")
        self.age(pdf)
        with writer(self.batches[1]):
            self.assertEqual(cleanup(True)["files"], 0)
        self.assertTrue((self.batches[0] / "overview.png").exists())

    def test_old_output_and_hardlink_protect_whole_batches(self):
        self.age(self.batches[0] / "overview.png", -20)
        Path("shared.png").hardlink_to(self.batches[1] / "overview.png")
        self.assertEqual(cleanup(True)["files"], 0)
        self.assertTrue((self.batches[1] / "blit-000.pdf").exists())

    def test_delivery_and_linked_subdirectory(self):
        for i in range(4):
            folder = self.proof(ROOT / "delivery" / f"{i:032x}", i)
            if i == 0:
                (folder / "pages").rename("outside")
                try:
                    (folder / "pages").symlink_to(Path("outside").resolve(), target_is_directory=True)
                except OSError:
                    # On Windows a missing directory must also protect the batch.
                    pass
                self.age(folder)
        self.assertEqual(cleanup(True)["files"], 18)
        self.assertTrue(Path("outside/page-1.png").is_file())

    def test_unknown_path_and_missing_file(self):
        report = self.batches[0] / "build-info.json"
        data = json.loads(report.read_text())
        data["outputs"]["../../outside.png"] = digest(report)
        write_json(report, data)
        self.age(report)
        (self.batches[1] / "overview.png").unlink()
        self.age(self.batches[1])
        self.assertEqual(cleanup(True)["files"], 0)

    def test_comparison_keeps_review_and_rejects_changed_pair(self):
        for i in range(4):
            batch = ROOT / "comparison" / f"{i:032x}"
            hashes = {}
            for side in ("base", "candidate"):
                folder = batch / side
                folder.mkdir(parents=True)
                for name in ("comparison.pdf", "page-1.png"):
                    file = folder / name
                    file.write_bytes(b"render")
                    self.age(file)
                hashes[side] = digest(file)
            report = batch / "report.json"
            write_json(report, dict(purpose="comparison-only", issue="000", pdf_sha256=hashes,
                                    images={s: [h] for s, h in hashes.items()}))
            if i == 0:
                review = batch / "detail-1.png"
                review.touch()
            if i == 1:
                file.write_bytes(b"edit")
                self.age(file)
            self.age(report, i)
            self.age(batch)
        self.assertEqual(cleanup(True)["files"], 16)
        self.assertTrue(review.exists())

    def test_rehearsal_keeps_two_sets(self):
        for i in range(3):
            folder = ROOT / "stress" / f"{i:032x}"
            cases = {}
            for case in ("baseline", "replacement", "rehearsal"):
                number = "000" if case == "baseline" else "999"
                self.proof(folder / case, number=number)
                cases[case] = dict(pdf_sha256=digest(folder / case / f"blit-{number}.pdf"))
            write_json(folder / "report.json", dict(purpose="local-editorial-rehearsal", cases=cases))
            self.age(folder / "report.json", i)
            self.age(folder)
        self.assertEqual(cleanup(True)["files"], 30)
