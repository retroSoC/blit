# SPDX-License-Identifier: MIT
import os
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from common import digest, write_json
import release
from metrics import collect


class CandidateTests(unittest.TestCase):
    def test_prototype_block(self):
        with self.assertRaisesRegex(ValueError, "Prototype"):
            release.prepare(SimpleNamespace(issue="000"))

    def test_synthetic_review_and_local_package(self):
        # Use only synthetic control data. Never edit a publication source.
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(temp.name)
        Path("issues/123/release-notes").mkdir(parents=True)
        issue = dict(id="123", status="reviewed", publication_date="2000-01-01",
                     authors=[], repository="https://example.org")
        write_json("issues/123/issue.json", issue)
        out = Path("build/123")
        out.mkdir(parents=True)
        Path("LICENSES").mkdir()
        for f in ("LICENSE", "LICENSING.md", "LICENSES/CC-BY-4.0.txt", "issues/123/release-notes/notes.md", out / "blit-123.pdf"):
            Path(f).write_text("test", encoding="utf-8")
        revision = "1"*40
        data = dict(dirty=False, fonts=[], pdf_sha256=digest(out / "blit-123.pdf"))
        review = dict(schema_version=1, decision="approved", issue="123", version="1.0.1",
                      reviewer="test fixture", revision=revision, pdf_sha256=data["pdf_sha256"],
                      notes_sha256=digest("issues/123/release-notes/notes.md"), checks=["editorial", "technical", "visual", "rights"])
        args = SimpleNamespace(issue="123", review="review", notes="issues/123/release-notes/notes.md", version="1.0.1", out_dir=None)
        with patch("release.verify", return_value=(data, [])), patch("release.records",
                return_value=(issue, [], set())), patch("release.git",
                side_effect=lambda *a: revision if a[0] == "rev-parse" else (a[-1] if a[0] == "ls-files" else "")):
            with patch.object(args, "notes", "references/private/photo.png"), self.assertRaises(ValueError):
                release.prepare(args)
            write_json("review", dict(review, revision="outdated"))
            with self.assertRaisesRegex(ValueError, "stale"):
                release.prepare(args)
            write_json("review", review)
            with patch.object(args, "check_only", True, create=True), patch.dict(data, pages=7):
                with patch("release.verify", return_value=(data, [])) as verify:
                    checked = release.prepare(args)
                    verify.assert_called_once_with("123", out)
                self.assertEqual(checked["pdf_sha256"], review["pdf_sha256"])
                self.assertEqual(checked["notes_sha256"], review["notes_sha256"])
                self.assertEqual(checked["human_authority"], "unverified")
                self.assertFalse(checked["published"] or checked["packaged"])
                self.assertNotIn(review["reviewer"], str(checked))
                write_json("review", dict(review, notes_sha256="0"*64))
                with self.assertRaisesRegex(ValueError, "stale"):
                    release.prepare(args)
                write_json("review", review)
                with patch("release.verify", side_effect=ValueError("Output changed")), self.assertRaisesRegex(
                        ValueError, "Output changed"):
                    release.prepare(args)
                self.assertFalse((out / "candidates").exists())
            result = release.prepare(args)
            self.assertFalse(result["published"])
            dest = Path(result["output"])
            self.assertEqual(dest.name, "issue-123-v1.0.1")
            for line in (dest / "SHA256SUMS").read_text().splitlines():
                sha, name = line.split("  ")
                self.assertEqual(digest(dest / name), sha)
            with self.assertRaisesRegex(ValueError, "Preserve"):
                release.prepare(args)

    def test_separate_windows(self):
        row = dict(kind="engineering", minutes=1, first_pass=True, interventions=0,
                   unauthorized_merges=0, private_leaks=0, unexpected_diffs=0, stale_branches=0)
        self.assertIsNone(collect([row])["engineering"]["baseline"])
        result = collect([row]*10 + [dict(row, minutes=2)]*10)["engineering"]
        self.assertEqual(result["baseline"]["median_minutes"], 1)
        self.assertEqual(result["latest"]["median_minutes"], 2)
