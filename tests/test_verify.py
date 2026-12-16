# SPDX-License-Identifier: MIT
"""Use a disposable checkout for all fault injection, never the working issue."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from common import compiler
from structure import english, reconcile
from verify import names


class Records(unittest.TestCase):
    def test_unregistered_dependency(self):
        for extra in ["references/private/000/die.png", "issues/000/assets/mystery.svg", ".env"]:
            with self.assertRaisesRegex(ValueError, "Undeclared"):
                reconcile("000", set(), {extra})

    def test_language(self):
        english("Verilog — page 6", "caption")
        with self.assertRaisesRegex(ValueError, "caption"):
            english(chr(0x4e2d), "caption")

    def test_spread_list(self):
        files = names("000", 32)
        self.assertEqual(len(files), 49)
        self.assertIn("spreads/06-07.png", files)
        self.assertNotIn("spreads/03-04.png", files)


class Integration(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        temp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(temp.cleanup)
        cls.repo = Path(temp.name)
        for name in ("scripts", "fonts", "issues", "templates", "examples"):
            shutil.copytree(ROOT / name, cls.repo / name)
        for name in ("requirements.txt", ".typst-version"):
            shutil.copyfile(ROOT / name, cls.repo / name)
        deps = [str(ROOT / ".local/deps"), os.environ.get("PYTHONPATH")]
        cls.env = dict(os.environ, TYPST=str(compiler()[0]),
                       PYTHONPATH=os.pathsep.join(filter(None, deps)), PYTHONIOENCODING="utf-8")

    def run_tool(self, *args, code=0, tool="build"):
        proc = subprocess.run([sys.executable, f"scripts/{tool}.py", "000", "--json", *args],
                              cwd=self.repo, env=self.env, capture_output=True, text=True,
                              encoding="utf-8", timeout=90)
        self.assertEqual(proc.returncode, code, proc.stdout + proc.stderr)
        data = json.loads(proc.stdout)
        self.assertEqual(data["exit_code"], code)
        return data

    def test_missing_and_corrupt_inputs_even_in_draft(self):
        for file, data, message in [
            (".typst-version", b"0.1.0", "Expected Typst"),
            ("fonts/barlow/Barlow-Bold.ttf", None, "Barlow-Bold.ttf"),
            ("fonts/barlow/Barlow-Regular.ttf", b"changed", "Checksum mismatch"),
            ("fonts/ibmplexmono/OFL.txt", b"changed", "Checksum mismatch"),
            ("issues/000/assets/led.svg", None, "Missing input"),
            ("issues/000/articles/blink.typ", None, "Missing input"),
            ("issues/000/main.typ", b"#unclosed(", "compilation"),
            ("issues/000/main.typ", b'#text(font:"MissingFaceABC")[test]', "font resolution"),
            ("issues/000/main.typ", b'#read("/references/private/fixture.txt")', "private reference"),
        ]:
            with self.subTest(file=file, expected=message):
                target = self.repo / file
                try:
                    if "private reference" in message:
                        private = self.repo / "references/private"
                        private.mkdir(parents=True, exist_ok=True)
                        (private / "fixture.txt").write_text("test")
                    if data is None:
                        target.unlink()
                    else:
                        target.write_bytes(data)
                    self.assertIn(message, self.run_tool("--draft", code=1)["message"])
                finally:
                    shutil.copyfile(ROOT / file, target)

    def test_metadata_and_credits(self):
        for file, key, field, value in [
            ("issue", "articles", "page", 9), ("issue", "articles", "author", "missing"),
            ("issue", "articles", "id", "layout"), ("issue", "sources", "used_in", ["missing"]),
            ("credits", "assets", "rights_status", "pending"),
            ("credits", "assets", "path", "../../README.md"),
        ]:
            with self.subTest(field=field):
                path = Path(f"issues/000/{file}.json")
                obj = json.loads((ROOT / path).read_text(encoding="utf-8"))
                obj[key][0][field] = value
                try:
                    (self.repo / path).write_text(json.dumps(obj), encoding="utf-8")
                    self.run_tool(code=1)
                finally:
                    shutil.copyfile(ROOT / path, self.repo / path)

    def test_partial_specimen_checks_files_but_allows_short_layout(self):
        path = Path("issues/000/main.typ")
        try:
            (self.repo / path).write_text('#set text(font: "Barlow")\nSpecimen.', encoding="utf-8")
            self.assertIn("rendered 1", self.run_tool(code=1)["message"])
            proof = self.run_tool("--draft")
            self.assertEqual(proof["pages"], 1)
            self.assertIn("rendered 1", proof["warnings"][0])
        finally:
            shutil.copyfile(ROOT / path, self.repo / path)

    def test_count_and_stale_previews(self):
        self.run_tool()
        path = Path("issues/000/main.typ")
        try:
            # Extra page in an isolated test copy, all required inputs retained.
            with (self.repo / path).open("a", encoding="utf-8") as f:
                f.write("\n#pagebreak()\nExtra test page\n")
            self.assertIn("rendered 33", self.run_tool(code=1)["message"])
            self.assertTrue(self.run_tool("--draft")["warnings"])
            self.assertIn("strict proof", self.run_tool(tool="verify", code=1)["message"])
        finally:
            shutil.copyfile(ROOT / path, self.repo / path)
        self.run_tool()
        self.assertEqual(self.run_tool(tool="verify")["pages"], 32)
        out = self.repo / "build/000"
        self.assertFalse((out / "pages/page-33.png").exists())
        self.assertFalse((out / "spreads/32-33.png").exists())
        (out / "pages/page-01.png").write_bytes(b"damaged")
        self.assertIn("Output changed", self.run_tool(tool="verify", code=1)["message"])

    def test_extracted_but_oversize_listing_blocks_packaging(self):
        path = Path("examples/blink/blink.v")
        try:
            with (self.repo / path).open("a", encoding="utf-8") as f:
                f.write("// " + "X" * 130 + "\n")
            self.assertEqual(self.run_tool()["pages"], 32)
            warnings = self.run_tool(tool="verify")["warnings"]
            self.assertTrue(any("Check RTL line" in w for w in warnings))
            self.assertIn("warnings", self.run_tool(tool="package_proof", code=1)["message"])
        finally:
            shutil.copyfile(ROOT / path, self.repo / path)

    def test_public_is_independent(self):
        self.run_tool("--out-dir", "build/000/isolated")
        info = self.run_tool("--out-dir", "build/000/isolated", tool="verify")
        self.assertEqual(info["warnings"], [])
        self.assertIn("Missing input", self.run_tool("--private-cover", code=1)["message"])

    def test_real_article_displaced_in_draft_and_strict_diagnostics(self):
        article = Path("issues/000/articles/briefs.typ")
        try:
            with (self.repo / article).open("a", encoding="utf-8") as source:
                source.write("\n#pagebreak()\nExtra page before the feature.\n")
            message = self.run_tool(code=1)["message"]
            self.assertIn("Expected 32 pages, rendered 33", message)
            self.assertIn("layout: expected page 6, found page 7", message)
            draft = self.run_tool("--draft")
            self.assertIn("blink: expected page 22, found page 23", draft["warnings"][0])
        finally:
            shutil.copyfile(ROOT / article, self.repo / article)
