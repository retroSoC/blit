# SPDX-License-Identifier: MIT
"""Use a disposable checkout for all fault injection, never the working issue."""
from functools import partial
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
        files = names("000", 317)
        self.assertEqual(len(files), 477)
        self.assertIn("pages/page-001.png", files)
        self.assertIn("pages/page-317.png", files)
        self.assertIn("spreads/98-99.png", files)
        self.assertIn("spreads/100-101.png", files)
        self.assertIn("spreads/118-119.png", files)
        self.assertIn("spreads/122-123.png", files)
        self.assertIn("spreads/128-129.png", files)
        self.assertIn("spreads/316-317.png", files)
        self.assertNotIn("spreads/318-319.png", files)
        self.assertIn("spreads/166-167.png", names("999", 168))
        self.assertIn("pages/page-01.png", names("000", 96))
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
                              encoding="utf-8", timeout=180)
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
            ("issues/000/people.json", None, "Missing input"),
            ("issues/000/assets/people/web/yuchi-miao.jpg", None, "fetch_assets.py 000"),
            ("issues/000/assets/spacemit/web/com260.png", None, "fetch_assets.py 000"),
            ("issues/000/assets/xuantie/web/th1520.jpg", b"wrong", "Asset checksum mismatch"),
            ("issues/000/assets/spacemit/web/k3.webp", None, "fetch_assets.py 000"),
            ("issues/000/assets/spacemit/web/v100-architecture.png", b"wrong", "Asset size mismatch"),
            ("issues/000/assets/espressif/web/ep-front.png", None, "fetch_assets.py 000"),
            ("issues/000/assets/briefs/web/poodle-toy.jpg", None, "fetch_assets.py 000"),
            ("issues/000/assets/espressif/s31-flow.svg", b"wrong", "Asset checksum mismatch"),
            ("issues/000/articles/esp-mosaico.typ", None, "Missing input"),
            ("issues/000/articles/blink.typ", None, "Missing input"),
            ("issues/000/main.typ", b"#unclosed(", "compilation"),
            ("issues/000/main.typ", b'#text(font:"MissingFaceABC")[test]', "font resolution"),
            ("issues/000/main.typ", b'#read("/references/private/fixture.txt")', "private reference"),
        ]:
            with self.subTest(file=file, expected=message):
                target = self.repo / file
                original = target.read_bytes()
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
                    target.write_bytes(original)

    def test_metadata_and_credits(self):
        for file, key, field, value in [
            ("issue", "articles", "page", 9), ("issue", "articles", "author", "missing"),
            ("issue", "articles", "id", "layout"), ("issue", "sources", "used_in", ["missing"]),
            ("credits", "assets", "rights_status", "pending"),
            ("credits", "assets", "path", "../../README.md"),
        ]:
            with self.subTest(field=field):
                path = Path(f"issues/000/{file}.json")
                original = (self.repo / path).read_bytes()
                obj = json.loads(original)
                obj[key][0][field] = value
                try:
                    (self.repo / path).write_text(json.dumps(obj), encoding="utf-8")
                    self.run_tool(code=1)
                finally:
                    (self.repo / path).write_bytes(original)

    def test_partial_specimen_checks_files_but_allows_short_layout(self):
        path = Path("issues/000/main.typ")
        original = (self.repo / path).read_bytes()
        try:
            (self.repo / path).write_text('#set text(font: "Barlow")\nSpecimen.', encoding="utf-8")
            self.assertIn("rendered 1", self.run_tool(code=1)["message"])
            proof = self.run_tool("--draft")
            self.assertEqual(proof["pages"], 1)
            self.assertIn("rendered 1", proof["warnings"][0])
        finally:
            (self.repo / path).write_bytes(original)

    def test_count_and_stale_previews(self):
        # The oversized draft itself supplies the stale preview for the strict rebuild.
        folder = "build/000/stale-previews"
        run = partial(self.run_tool, "--out-dir", folder)
        out = self.repo / folder
        extra = out / "pages/page-318.png"
        path = Path("issues/000/main.typ")
        original = (self.repo / path).read_bytes()
        try:
            # Extra page in an isolated test copy, all required inputs retained.
            with (self.repo / path).open("a", encoding="utf-8") as f:
                f.write("\n#pagebreak()\nExtra test page\n")
            self.assertIn("rendered 318", run(code=1)["message"])
            self.assertFalse((out / "build-info.json").exists())
            self.assertTrue(run("--draft")["warnings"])
            self.assertTrue(extra.is_file())
            self.assertIn("strict proof", run(tool="verify", code=1)["message"])
        finally:
            (self.repo / path).write_bytes(original)
        run()
        self.assertEqual(run(tool="verify")["pages"], 317)
        self.assertFalse(extra.exists())
        self.assertTrue((out / "spreads/316-317.png").exists())
        (out / "pages/page-001.png").write_bytes(b"damaged")
        self.assertIn("Output changed", run(tool="verify", code=1)["message"])

    def test_extracted_but_oversize_listing_blocks_packaging(self):
        path = Path("examples/blink/blink.v")
        original = (self.repo / path).read_bytes()
        try:
            with (self.repo / path).open("a", encoding="utf-8") as f:
                f.write("// " + "X" * 130 + "\n")
            self.assertEqual(self.run_tool()["pages"], 317)
            warnings = self.run_tool(tool="verify")["warnings"]
            self.assertTrue(any("Check RTL line" in w for w in warnings))
            self.assertIn("warnings", self.run_tool(tool="package_proof", code=1)["message"])
        finally:
            (self.repo / path).write_bytes(original)

    def test_public_is_independent(self):
        self.run_tool("--out-dir", "build/000/isolated")
        info = self.run_tool("--out-dir", "build/000/isolated", tool="verify")
        self.assertEqual(info["warnings"], [])
        self.assertIn("Missing input", self.run_tool("--private-cover", code=1)["message"])

        import pypdf
        pdf = pypdf.PdfReader(self.repo / "build/000/isolated/blit-000.pdf")
        # Every page is checked below. Extract this immutable proof once per test.
        texts = [page.extract_text() for page in pdf.pages]
        root = self.repo / "issues/000"
        assets = json.loads((root / "credits.json").read_text(encoding="utf-8"))["assets"]
        records = {a["id"]: a for a in assets}
        # Check repeated crops too. One mention in the colophon is insufficient.
        cover = ["ecos-chip-layout", "ecos-board", "ecos-robot", "ecos-pixel-art"]
        build = json.loads((self.repo / "build/000/isolated/build-info.json").read_text(encoding="utf-8"))
        inputs = build["inputs"]
        revision = next(arg.removeprefix("revision=") for arg in build["commands"][0]["argv"]
                        if arg.startswith("revision="))
        self.assertIn(f"Source / {revision}", " ".join(texts[-3].split()))
        team = ["team-shuttle", "team-student", "team-collaboration", "team-compiler"]
        articles = json.loads((root / "issue.json").read_text(encoding="utf-8"))["articles"]
        groups = next(row for row in articles if row["id"] == "ecos-team")["collections"]
        wall = [name for group in groups for name in group["plates"]]
        for name in cover + wall + ["team-mark"]:
            self.assertEqual(inputs[records[name]["path"]], records[name]["sha256"])
        # One pinned image supplies the die and its lens. The robot is drawn locally.
        self.assertIn(records["robot-outline"]["path"], inputs)
        self.assertEqual({p for p in inputs if "/assets/cover/first-party/" in p},
                         {records[k]["path"] for k in cover})
        text = texts[0]
        self.assertNotIn("Prototype 0", text)
        self.assertIn("OPEN SILICON MONTHLY INAUGURAL ISSUE · SPECIAL EDITION ISSUE 000",
                      " ".join(text.split()))
        self.assertIn("INSIDE THE CHIP", text.splitlines())
        self.assertIn("© ECOS / First tapeout with ECOS open source EDA", text.splitlines())
        self.assertNotIn("Full layout", text)
        self.assertNotIn("retrosoc", text.lower())
        for phrase in ("PLL", "RAM MACROS", "STANDARD CELLS", "PAD RING",
                       "How to read a chip layout / 34", "317 PAGES"):
            self.assertIn(phrase, " ".join(text.split()))
        links = [a.get_object() for a in pdf.pages[0]["/Annots"]]
        starts = {pdf.get_page_number(a["/Dest"][0].get_object()) + 1 for a in links if "/Dest" in a}
        self.assertEqual(starts, {34, 279})
        self.assertTrue(all(float(a["/Rect"][1]) > 40 for a in links))
        self.assertEqual([a["/A"]["/URI"] for a in links if "/A" in a],
                         [records["ecos-chip-layout"]["source_url"]])
        self.assertIn(records["robot-outline"]["reference_url"],
                      [a.get_object().get("/A", {}).get("/URI") for a in pdf.pages[-2]["/Annots"]])
        self.assertIn("Robot line art by Blit", texts[-2])
        self.assertIn("All rights reserved. Used with permission.",
                      " ".join(texts[-2].split()))
        directory = pdf.pages[5]
        roster = json.loads((root / "people.json").read_text(encoding="utf-8"))
        names = [p["name"] for p in roster["editors"] + roster["contributors"]]
        printed = texts[5].splitlines()
        self.assertEqual([word for word in printed if word in names], names)
        self.assertIn("SAMPLE CONTRIBUTOR PROFILES FOR LAYOUT REVIEW ONLY.", printed)
        self.assertIn("06–07", texts[1])
        self.assertIn("WRITE FOR BLIT", " ".join(texts[6].split()))
        urls = [a.get_object()["/A"]["/URI"] for a in directory["/Annots"] if "/A" in a.get_object()]
        self.assertEqual(urls, [records["editor-yuchi"]["source_url"]] * 3)
        self.assertIn(records["editor-yuchi"]["credit_text"], texts[5])
        portraits = [o.get_object() for o in directory["/Resources"]["/XObject"].values()
                     if o.get_object()["/Subtype"] == "/Image"]
        self.assertEqual(len(portraits), 1)
        self.assertEqual(portraits[0]["/Filter"], "/DCTDecode")
        self.assertEqual(portraits[0].get_data(), (self.repo / records["editor-yuchi"]["path"]).read_bytes())
        self.assertIn("We founded Blit", texts[7])
        for n, initials in ((6, "YM"), (6, "HL"), (72, "YM"), (269, "HL"), (279, "HL")):
            self.assertIn(initials, texts[n-1].split())
        for n in (72, 73):
            self.assertIn("By Yuyang Miao", texts[n-1])
        for n in (34, 74, 233, 237, 245, 253, 261):
            page = pdf.pages[n-1]
            photos = [x.get_object() for x in page["/Resources"]["/XObject"].values()
                      if x.get_object().get("/Filter") == "/DCTDecode" and x.get_object().get("/Width") == 460]
            self.assertEqual(len(photos), 1)
            self.assertEqual(photos[0].get_data(), portraits[0].get_data())
        self.assertIn("External collaboration", texts[8])
        self.assertIn("ECOS Team founded Blit", " ".join(texts[-3].split()))
        self.assertNotIn("local preview", texts[-3].lower())
        self.assertNotIn("Shuttle data", texts[7])
        self.assertIn("08–25", texts[1])
        self.assertIn("THE CHIP WALL", " ".join(texts[9].split()))
        self.assertIn("FROM DESIGN TO SILICON", " ".join(texts[10].split()))
        series = next(a for a in articles if a["id"] == "physical-design")
        city = records[series["hero_art"]]
        self.assertEqual(inputs[city["path"]], city["sha256"])
        for key in city["used_in"]:
            n = next(a["page"] for a in articles if a["id"] == key)
            links = [a.get_object().get("/A", {}).get("/URI") for a in pdf.pages[n-1]["/Annots"]]
            self.assertIn(city["source_url"], links)
            self.assertFalse(any(url and "issue-000-assets-v1.0.6" in url for url in links))
        first = pdf.pages[series["page"]-1]
        self.assertIn(city["credit_text"], texts[series["page"]-1])
        self.assertEqual([im.image.size for im in first.images], [(1086, 1448)])
        self.assertIn("Where would you put the bakery?", texts[series["page"]])
        photo_uses = {1: ["ecos-chip-layout"], 2: ["ecos-chip-layout", "team-mark"],
                      4: ["ecos-board", "ecos-pixel-art"],
                      6: ["editor-yuchi"],
                      8: team[:1], 9: team[1:], 10: groups[0]["plates"],
                      11: groups[1]["plates"] + groups[2]["plates"],
                      28: ["brief-usp"], 30: ["pick-bpi", "pick-com"], 33: ["ecos-chip-layout"],
                      41: ["wafer"], 42: ["team-mark", "factory-t1"], 49: ["team-shuttle"], 260: ["diode"], 261: ["diode"], 268: ["ecos-board"], 275: ["pico"], 279: ["ecos-robot"],
                      280: ["ecos-robot"], 283: ["poppy"], 285: ["pick-lite-top", "pick-duo", "pick-pico", "pick-pro", "pick-thing"],
                      287: ["k3-kit", "k3-render"], 288: ["k3-architecture"], 289: ["v100-render"],
                      290: ["v100-architecture"], 291: ["c950-render"], 292: ["c950-architecture"],
                      294: ["th1520"], 295: ["ep-p4", "ep-p4-map"],
                      297: ["ep-s31", "ep-front"],
                      299: ["pick-lpi"], 300: ["pick-lpc", "th1520"],
                      301: ["pick-lite-lab"], 302: ["pick-bpi"], 303: ["pick-com"],
                      304: ["pick-com", "k3-kit"], 305: ["pick-duo"], 306: ["pick-duo"],
                      307: ["pick-k-poweron"], 308: ["pick-pico"], 309: ["pick-long-diagram", "pick-longb"],
                      310: ["pick-xiao-f", "pick-xiao-b"],
                      311: ["ep-display", "ep-front"], 312: ["ep-front", "ep-back"],
                      316: cover + wall + ["team-mark"] + ["wafer", "diode", "pico", "poppy", "k3-kit", "th1520",
                                   "k3-render", "k3-architecture", "v100-render", "v100-architecture",
                                   "c950-render", "c950-architecture"],
                      len(pdf.pages): ["ecos-pixel-art"]}
        photo_uses.update({n: ["ecos-chip-layout"] for n in range(34, 40)})
        photo_uses.update({n: ["ecos-board"] for n in range(269, 275)})
        milestones = json.loads((root / "milestones.json").read_text(encoding="utf-8"))["events"]
        photo_uses[12] = [e["sticker"] for e in milestones if e["sticker"]]
        for event in milestones:
            photo_uses[12 + event["offset"]] = event["images"]
            photo_uses[316].extend(event["images"])
        tour = [a for a in articles if a.get("project_group") == "external"]
        self.assertEqual(len([k for k in records if k.startswith("tour-")]), 166)
        self.assertEqual(len(pdf.pages[2].images), 0)
        for row in tour:
            photo_uses[row["page"]] = ["tour-" + row["photo"]]
            manuscript = json.loads((root / row["file"]).with_suffix(".json").read_text(encoding="utf-8"))
            for n, body in enumerate(manuscript["pages"], row["page"] + 1):
                photo_uses[n] = ["tour-" + art["key"] for art in body["images"]]
        for page, ids in photo_uses.items():
            links = {a.get_object().get("/A", {}).get("/URI") for a in pdf.pages[page-1]["/Annots"]}
            for name in ids:
                self.assertIn(records[name]["source_url"], links, (page, name))
                if name.startswith("ep-"):
                    self.assertIn(records[name]["license_url"], links, (page, name))
                    self.assertIn(records[name]["credit_text"], texts[page-1])
        from openers_review import handout as opening_pairs
        opening_pdf = self.repo / "openings.pdf"
        full_issue = json.loads((root / "issue.json").read_text(encoding="utf-8"))
        rows = opening_pairs(self.repo / "build/000/isolated/blit-000.pdf", full_issue, opening_pdf)
        self.assertEqual(len(rows), 8)
        self.assertEqual(len(pypdf.PdfReader(opening_pdf, strict=True).pages), 16)
        from briefs_review import board_guides, handout
        news = self.repo / "in-brief.pdf"
        plan = json.loads((root / "issue.json").read_text(encoding="utf-8"))
        notices = handout(pypdf.PdfReader(self.repo / "build/000/isolated/blit-000.pdf"), plan, records, news)
        excerpt = pypdf.PdfReader(news, strict=True)
        self.assertEqual(len(excerpt.pages), 4)
        self.assertEqual({k: data[0] for k, data in excerpt.attachments.items()}, notices)
        self.assertIn(records["brief-usp"]["credit_text"], notices["In-Brief-credits.txt"].decode())
        links = {a.get_object()["/A"]["/URI"] for a in excerpt.pages[2]["/Annots"]}
        self.assertTrue(set(board_guides(plan).values()) <= links)
        inventory = json.loads((root / "articles/retrosoc/spotlight.json").read_text(encoding="utf-8"))
        r1 = next(a["page"] for a in articles if a["id"] == "retrosoc")
        for i, figure in enumerate(inventory["figures"], 1):
            record = records["retrosoc-" + figure["id"]]
            self.assertEqual(inputs[record["path"]], record["sha256"])
            uri = f'{inventory["repository"]}/blob/{inventory["commit"]}/{figure["source"]}'
            for n in [r1 - 1 + leaf for leaf in figure["leaves"]]:
                page = pdf.pages[n-1]
                self.assertIn(f"Fig. {i:02}", texts[n-1])
                self.assertIn(uri, [a.get_object().get("/A", {}).get("/URI") for a in page["/Annots"]])
        from spotlight_review import bookmarks, check_pdk, vector_pages
        avatar = records["editor-yuchi"]
        vector_pages(pdf, r1, 36, author_photo=avatar)
        with self.assertRaisesRegex(ValueError, "Unexpected PDF image"):
            vector_pages(pdf, r1, 36)
        with self.assertRaisesRegex(ValueError, "approved JPEG"):
            vector_pages(pdf, r1, 36, author_photo=avatar | {"sha256": "0"*64})
        with self.assertRaisesRegex(ValueError, "inside the R1 byline"):
            vector_pages(pdf, 6, 1, author_photo=avatar)
        check_pdk(pdf, plan, records)
        self.assertEqual(bookmarks(pdf)["Project Spotlight / ICsprout 55nm Open Source PDK"], 72)
        self.assertEqual(bookmarks(pdf)["Project Spotlight / One Student One Chip"], 110)
        self.assertIn("By Blit Editorial Team", " ".join(texts[109].split()))
        self.assertIn("One Student One Chip", texts[1])
        self.assertNotIn("local editorial proof", texts[-3].lower())
        self.assertNotIn("world", texts[71].lower())
        self.assertNotIn("retrosoc", texts[72].lower())
        self.assertFalse(any("/Dest" in r.get_object() for r in pdf.pages[72]["/Annots"]))
        self.assertEqual(list(bookmarks(pdf).values()),
                         [2, 4, 6, 7, 8, 10, 12, 26, 28, 32, 34, 42, 43, 44, 50, 56, 62, 72, 74, 80, 92, 98, 106, 108,
                          110, 116, 117, 118, 126, 134, 142, 150, 158, 166, 174, 182, 190, 198, 206, 214, 222, 230, 232, 236, 237, 243, 245, 251, 253, 259, 261, 267, 269, 277, 279, 285, 287, 291,
                          295, 299, 301, 302, 303, 305, 307, 308, 309, 310, 311, 313, 315, 317])
        # Exercise the same link remapping and pixel checks used for the four-page excerpt.
        from io import BytesIO
        from team_review import check_excerpt
        issue = json.loads((root / "issue.json").read_text(encoding="utf-8"))
        entry = next(row for row in articles if row["id"] == "ecos-team")
        sources = {s["id"]: s["url"] for s in issue["sources"] if entry["id"] in s["used_in"]}
        writer = pypdf.PdfWriter()
        first = entry["page"] - 1
        writer.append(pdf, pages=(first, first + entry["pages"]))
        data = BytesIO()
        writer.write(data)
        excerpt = pypdf.PdfReader(data, strict=True)
        plates = check_excerpt(entry, pdf, excerpt, records, sources, {"inputs": inputs})
        self.assertEqual(plates["E07"]["used_on"], [8, 11])
        self.assertEqual(plates["S02"]["used_on"], [9, 10])
        self.assertEqual(len(plates), 21)
        for n, text in enumerate(texts, 1):
            words = " ".join(text.split())
            expected = n == 285 or 287 <= n <= 312
            self.assertEqual(words.count("Editor Recommendation"), int(expected), n)
            if 287 <= n <= 298:
                self.assertIn("BLIT / 000", words)
                self.assertIn("INDEPENDENT PROFILE BY BLIT", words)
                self.assertIn("No sponsorship or affiliation.", words)
                if n <= 292 or n in (295, 297):
                    self.assertIn(records[photo_uses[n][-1]]["credit_text"], words)
        self.assertIn("Ten boards.", texts[285])
        self.assertIn("ESP32-P4", texts[294])
        self.assertIn("ESP32-S31", texts[296])
        for n in (286, 313, 314):
            page = pdf.pages[n-1]
            self.assertIn("ESP-Mosaico", texts[n-1])
            links = [r.get_object() for r in page["/Annots"]]
            self.assertIn(311, [pdf.get_page_number(r["/Dest"][0].get_object())+1 for r in links if "/Dest" in r])
        exercise = " ".join(texts[311].split())
        for label in ("V1.0", "V1.2", "BMI270", "No hardware test.", "idf.py --preview set-target esp32s31"):
            self.assertIn(label, exercise)
        notices = {Path(name).name: entry[0] for name, entry in pdf.attachments.items()}
        self.assertEqual(set(notices), {"Apache-2.0.txt", "Picks-notices.txt"})
        self.assertEqual(notices["Apache-2.0.txt"], (self.repo / records["sp-notice"]["path"]).read_bytes())
        picks = notices["Picks-notices.txt"].decode("utf-8")
        self.assertIn((self.repo / records["picks-notices"]["path"]).read_text(encoding="utf-8"), picks)
        for name, row in records.items():
            if name.startswith(("pick-", "ep-")):
                self.assertIn(row["source_url"], picks)
                self.assertIn(row["credit_text"], picks)

    def test_rehearsal_cannot_relabel_a_pinned_cover(self):
        from contextlib import chdir
        from layout_stress import apply_edit
        from structure import records
        # Use the real rehearsal editor in a throwaway copy of the test checkout.
        with chdir(self.repo):
            src = Path("issues/999")
            shutil.copytree("issues/000", src)
            apply_edit(src, extend=False)
            _, assets, _ = records("999", "public")
            cover = next(a for a in assets if a["id"] == "ecos-chip-layout")
            self.assertTrue(cover["release_tag"].startswith("issue-000-assets-"))
            path = src / "credits.json"
            data = json.loads(path.read_text(encoding="utf-8"))
            changed = next(a for a in data["assets"] if a["id"] == cover["id"])
            changed["source_url"] = changed["source_url"].replace("issue-000-", "issue-999-")
            path.write_text(json.dumps(data), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "Modified fixture release pin"):
                records("999", "public")

    def test_real_article_displaced_in_draft_and_strict_diagnostics(self):
        article = Path("issues/000/articles/briefs.typ")
        original = (self.repo / article).read_bytes()
        try:
            with (self.repo / article).open("a", encoding="utf-8") as source:
                source.write("\n#pagebreak()\nExtra page before the feature.\n")
            message = self.run_tool(code=1)["message"]
            self.assertIn("Expected 317 pages, rendered 318", message)
            self.assertIn("layout: expected page 34, found page 35", message)
            draft = self.run_tool("--draft")
            self.assertIn("blink: expected page 261, found page 262", draft["warnings"][0])
        finally:
            (self.repo / article).write_bytes(original)
