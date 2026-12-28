# SPDX-License-Identifier: MIT
"""Keep strict rejection, draft export and both sides of every spread independent."""
from contextlib import chdir
import json
from pathlib import Path
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
import build
from verify import check_images


class RenderOrder(unittest.TestCase):
    def setUp(self):
        root = Path(self.enterContext(tempfile.TemporaryDirectory())).resolve()
        (root / "requirements.txt").write_bytes((build.ROOT / "requirements.txt").read_bytes())
        self.enterContext(chdir(root))
        self.args = SimpleNamespace(issue="123", draft=False, private_cover=False, out_dir=None, json=True)
        self.out = Path("build/123")
        self.out.mkdir(parents=True)
        self.prior = self.out / "build-info.json"
        self.prior.write_bytes(b"previous proof")
        self.input = Path("source.typ")
        self.input.write_text("initial")
        self.calls = []
        self.inputs = ["source.typ"]
        self.count = 2
        self.expected = dict(expected_pages=1, prototype_epoch=0)
        self.enterContext(patch.object(build, "ROOT", root))
        self.enterContext(patch.object(build, "git", return_value=None))
        self.enterContext(patch.object(build, "compiler", return_value=(sys.executable, "test")))
        self.enterContext(patch.object(build, "check_issue", return_value=root))
        self.enterContext(patch.object(build, "records", return_value=(self.expected, [], {"source.typ"})))
        self.enterContext(patch.object(build, "fonts", return_value=[]))
        self.enterContext(patch("pypdf.PdfReader", side_effect=lambda path: SimpleNamespace(pages=range(self.count))))
        self.enterContext(patch("build.subprocess.run", side_effect=self.compile))

    def compile(self, cmd, **kwargs):
        self.calls.append("png" if "--ppi" in cmd else "pdf")
        if "--ppi" in cmd and getattr(self, "mutate", False):
            self.input.write_text("changed")
        return SimpleNamespace(returncode=0, stderr="", stdout=json.dumps({"inputs": self.inputs}))

    def rejected(self, message, calls):
        with self.assertRaisesRegex(ValueError, message):
            build.build(self.args)
        self.assertEqual(self.calls, calls)
        self.assertEqual(list(self.out.iterdir()), [self.prior])
        self.assertEqual(self.prior.read_bytes(), b"previous proof")

    def test_mismatch_never_exports_or_replaces(self):
        self.rejected("Expected 1 pages, rendered 2", ["pdf"])

    def test_input_errors_win_over_mismatch(self):
        for name, error in [("references/private/test.pdf", "private"), ("unknown", "Undeclared")]:
            with self.subTest(name=name):
                self.calls.clear()
                self.inputs = [name]
                self.rejected(error, ["pdf"])

    def test_draft_still_requires_all_previews(self):
        self.args.draft = True
        self.rejected("numbered PNGs disagree", ["pdf", "png"])

    def test_success_path_detects_input_drift(self):
        self.count = 1
        self.mutate = True
        self.rejected("Source changed", ["pdf", "png"])

    def test_cleanup_only_after_opted_in_local_strict_build(self):
        from PIL import Image

        def render(cmd, **kwargs):
            path = Path(cmd[-1].replace("{0p}", "1"))
            if path.suffix == ".png":
                Image.new("RGB", (10, 15)).save(path)
            else:
                path.write_bytes(b"proof")
            return self.compile(cmd, **kwargs)

        self.count = 1
        self.args.issue = "000"
        with patch("build.subprocess.run", side_effect=render), patch("cleanup.cleanup") as clean, \
                patch.dict(build.os.environ, CI=""):
            clean.return_value = {"message": "Retention checked"}
            build.build(self.args)
            Path("build/000/.auto-clean").touch()
            self.args.draft = True
            build.build(self.args)
            self.args.draft = False
            with patch.dict(build.os.environ, CI="true"):
                build.build(self.args)
            clean.assert_not_called()
            result = build.build(self.args)
            clean.assert_called_once_with(apply=True)
            self.assertIn("Retention checked", result["message"])


class SpreadPairs(unittest.TestCase):
    def test_pairs_checked_once_including_right_side_and_unpaired_last_page(self):
        from PIL import Image
        with tempfile.TemporaryDirectory() as d:
            out = Path(d)
            (out / "pages").mkdir()
            files = []
            for n in range(1, 5):
                path = out / f"pages/page-{n}.png"
                image = Image.new("RGB", (25, 40), (n, n, n))
                image.putpixel((2, 2), (250, 251, 252))
                image.save(path)
                files.append(path)
            build.previews(files, out)
            spreads = out / "spreads"
            path = spreads / "02-03.png"
            self.assertEqual(list(spreads.iterdir()), [path])
            pages = [{"size": [15, 24]}] * 4
            with patch.object(Image, "open", wraps=Image.open) as opened:
                check_images(out, pages)
                self.assertEqual(sum(c.args[0] == path for c in opened.call_args_list), 1)
            with Image.open(path) as spread:
                proof = spread.copy()
            for x, page in [(0, 2), (25, 3)]:
                with self.subTest(page=page):
                    damaged = proof.copy()
                    damaged.putpixel((x, 0), (255, 255, 255))
                    damaged.save(path)
                    with self.assertRaisesRegex(ValueError, f"spread for page {page}"):
                        check_images(out, pages)
