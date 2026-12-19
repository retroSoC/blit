# SPDX-License-Identifier: MIT
"""Verify the founders profile and export a linked excerpt and two high-resolution spreads."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from common import cli, compiler, digest, output_path, parser, read_json, write_json
from spotlight_review import bookmarks
from publish import replace
from structure import require
from verify import verify


def links(page):
    return [str(a.get_object()["/A"]["/URI"]) for a in page.get("/Annots", []) if "/A" in a.get_object()]


def render_spread(folder, start, info):
    from PIL import Image

    # Reuse the verified revision and timestamp, without copying source paths from the report.
    label = (info["revision"] or "unversioned")[:12]
    if info["dirty"]:
        label += " + edits"
    command = [str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
               "--ignore-system-fonts", "--ignore-embedded-fonts", "--input", "edition=public",
               "--input", f"revision={label}", "--creation-timestamp", str(info["timestamp"]),
               "--pages", f"{start}-{start+1}", "--ppi", "300",
               "issues/000/main.typ", str(folder / "team-{p}.png")]
    result = subprocess.run(command, capture_output=True, text=True, encoding="utf-8")
    require(result.returncode == 0 and not result.stderr, result.stderr)
    path = folder / f"{start:02}-{start+1:02}-300ppi.png"
    with Image.open(folder / f"team-{start}.png") as left, Image.open(folder / f"team-{start+1}.png") as right:
        require(left.size == right.size, "Mismatched founders leaves")
        pair = Image.new("RGB", (2 * left.width, left.height))
        pair.paste(left)
        pair.paste(right, (left.width, 0))
        pair.save(path, dpi=(300, 300))
    return path


def gallery(article):
    """Map each short figure label to the ordered collection in the issue record."""
    return {f'{group["prefix"]}{i:02}': dict(id=name, collection=group["title"],
                                             page=article["page"] + group["offset"])
            for group in article["collections"] for i, name in enumerate(group["plates"], 1)}


def jumps(reader, page, offset=0):
    return [reader.get_page_number(a.get_object()["/Dest"][0].get_object()) + 1 - offset
            for a in page.get("/Annots", []) if "/Dest" in a.get_object()]


def check_mark(page, mark):
    # An overlay against the graphite page darkens the orange in PDF readers.
    # Inspect only the marked SVG span, independently of Typst's PNG renderer.
    ops = page.get_contents().operations
    spans = [n for n, (args, op) in enumerate(ops)
             if op == b"BDC" and args[1].get("/Alt") == mark["title"]]
    require(len(spans) == 1, "Missing tagged ECOS mark")
    start = spans[0]
    end = next((j for j in range(start+1, len(ops)) if ops[j][1] == b"EMC"), None)
    require(end is not None, "Unclosed logo span")
    shape = ops[start:end]
    paints = [tuple(round(float(v)*255) for v in args) for args, op in shape if op == b"scn"]
    paths = [op for _, op in shape]
    require((255, 113, 13) in paints and (255,) in paints and paths.count(b"c") >= 4
            and b"S" in paths and b"f" in paths and b"Do" not in paths and b"gs" not in paths,
            "Check ECOS vector mark, original colors and normal compositing")


def check_images(page, labels, plates, credits, info):
    from PIL import Image

    # Use the PDF drawing order to associate image objects with their captions,
    # including different plates with identical native dimensions.
    images = {im.name.rsplit(".", 1)[0]: im for im in page.images}
    ops = page.get_contents().operations
    order = []
    for n, (args, op) in enumerate(ops):
        if op != b"Do":
            continue
        key = str(args[0]).removeprefix("/")
        matrix, step = ops[n-1]
        require(key in images and step == b"cm" and matrix[1] == matrix[2] == 0,
                "Unexpected plate transform or object")
        order.append((images[key], matrix))
    require(len(order) == len(images) == len(labels), "Check the founders image count")
    for code, (image, matrix) in zip(labels, order):
        item = credits[plates[code]["id"]]
        require(item["source_url"] in links(page) and item["creator"] == "ECOS Team"
                and info["inputs"][item["path"]] == item["sha256"], f"Check the source for {code}")
        w, h = float(matrix[0]), float(matrix[3])
        with Image.open(item["path"]) as source:
            require(source.size == image.image.size == (item["pixel_width"], item["pixel_height"])
                    and min(w, h) > 0 and abs(w/h - source.width/source.height) < 0.00001,
                    f"Check native dimensions and aspect ratio for {code}")
            if source.format == "JPEG":
                # pypdf may re-encode decoded JPEGs. Check the DCT stream instead.
                obj = image.indirect_reference.get_object()
                require(obj["/Filter"] == "/DCTDecode" and obj.get_data() == Path(item["path"]).read_bytes(),
                        f"JPEG changed for {code}")
            else:
                require(source.convert("RGBA").tobytes() == image.image.convert("RGBA").tobytes(),
                        f"Pixels changed for {code}")


def check_excerpt(article, full, part, records, sources, info):
    import re
    start = article["page"] - 1
    plates = gallery(article)
    marks = {chapter["title"]: 1 + chapter["offset"] for chapter in article["chapters"]}
    require(len(part.pages) == article["pages"] and bookmarks(part) == marks,
            "Check both founders spreads and bookmarks")
    require(set(sources.values()) <= {url for pg in part.pages for url in links(pg)},
            "Missing founders resource")
    mark = records["team-mark"]
    check_mark(part.pages[0], mark)
    expected_targets = [[4], [3, 4, 4, 3], [], [1, 1]]
    leads = [["E07"], ["S02", "C03", "E02"]]
    for i, page in enumerate(part.pages):
        number = start + i + 1
        original = full.pages[number-1]
        text = page.extract_text()
        require(text == original.extract_text() and links(page) == links(original)
                and jumps(part, page) == jumps(full, original, start) == expected_targets[i],
                f"Check excerpt text or links from page {number}")
        require("ECOS Team" in text and "Editor Recommendation" not in text, "Check founders attribution")
        if i == 0:
            require("Shuttle data" not in text and {sources["ecos-official"], sources["ecos-talk"]}
                    <= set(links(page)), "Check logo and shuttle reference")
        labels = list(dict.fromkeys(re.findall(r"\b[SCE]\d\d\b", text)))
        expected = leads[i] if i < len(leads) else [k for k, p in plates.items() if p["page"] == number]
        require(set(labels) == set(expected), f"Check printed plate labels on page {number}")
        check_images(page, labels, plates, records, info)
        for code in labels:
            plates[code].setdefault("used_on", []).append(number)
    return plates


def make_review(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    article = next(a for a in issue["articles"] if a["id"] == "ecos-team")
    author = next(a["credit"] for a in issue["authors"] if a["id"] == article["author"])
    start, length = article["page"], article["pages"]
    pdf = out / "blit-000.pdf"
    full = PdfReader(pdf, strict=True)
    credits = {a["id"]: a for a in read_json("issues/000/credits.json")["assets"]}
    sources = {s["id"]: s["url"] for s in issue["sources"] if article["id"] in s["used_in"]}
    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        folder = Path(tmp)
        target = folder / "ecos-team.pdf"
        writer = PdfWriter()
        writer.append(full, pages=(start - 1, start - 1 + length))
        writer.add_metadata({"/Title": "ECOS Team and The Chip Wall / Blit 000", "/Author": author,
                             "/Subject": "Founders / Editorial proof"})
        writer.write(str(target))
        part = PdfReader(target, strict=True)
        plates = check_excerpt(article, full, part, credits, sources, info)
        spreads = [render_spread(folder, n, info) for n in range(start, start+length, 2)]
        require(digest(pdf) == info["pdf_sha256"] and
                all(digest(path) == sha for path, sha in info["inputs"].items()), "Inputs changed during review")
        figures = []
        for code, plate in plates.items():
            item = credits[plate["id"]]
            figures.append(dict(code=code, **plate, source=item["source_url"], sha256=item["sha256"]))
        result = dict(schema_version=2, issue="000", revision=info["revision"], dirty=info["dirty"],
                      scope="public-proof", first_page=start, pages=length, issue_pages=info["pages"],
                      proof_sha256=info["pdf_sha256"], excerpt_sha256=digest(target),
                      spread_sha256={p.name: digest(p) for p in spreads}, spread_ppi=300,
                      logo_sha256=credits["team-mark"]["sha256"], figures=figures, warnings=warnings)
        for path in [target, *spreads]:
            replace(path, dest / path.name)
        write_json(dest / "ecos-team-verification.json", result)
    return dict(message=f"Verified founders and chip wall in {dest}", **result)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
