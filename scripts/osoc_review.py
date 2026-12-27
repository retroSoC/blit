# SPDX-License-Identifier: MIT
"""Audit the OSOC readers, photo credits and print previews after strict verification."""
from hashlib import sha256
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from classroom_review import jumps, sheets, urls
from common import cli, digest, output_path, parser, read_json, write_json
from pdfcheck import expected_marks
from publish import replace
from spotlight_review import bookmarks
from structure import require
from verify import verify


def audit_reader(full, issue, path, start, end):
    from pypdf import PdfReader

    reader = PdfReader(path, strict=True)
    require(len(reader.pages) == end - start + 1, f"Check length of {path.name}")
    marks = {name: n - start + 1 for name, n in expected_marks(issue) if start <= n <= end}
    require(bookmarks(reader) == marks, f"Check outline of {path.name}")
    external = internal = 0
    for n, page in enumerate(reader.pages, start):
        old = full.pages[n - 1]
        require(page.get_contents().get_data() == old.get_contents().get_data(),
                f"Changed content on page {n}")
        expected = [i - start + 1 for i in jumps(full, old) if start <= i <= end]
        require(jumps(reader, page) == expected and urls(page) == urls(old)
                and len(page.get("/Annots", [])) == len(expected) + len(urls(page)),
                f"Broken links on page {n}")
        external += len(urls(page))
        internal += len(expected)
    return dict(file=path.name, pages=len(reader.pages), bookmarks=marks, internal=internal,
                external=external, sha256=digest(path))


def check_photos(doc, story, assets):
    from PIL import Image

    photos = {a["title"]: a for a in assets if story["id"] in a["used_in"]}
    inspected = []
    for offset in range(story["pages"]):
        folio = story["page"] + offset
        page = doc.pages[folio - 1]
        ops = page.get_contents().operations
        for index, (args, op) in enumerate(ops):
            if op != b"Do":
                continue
            tag, marker = ops[index - 3]
            require(marker == b"BDC" and tag[1].get("/Alt") in photos, f"Untagged image on {folio}")
            asset = photos[tag[1]["/Alt"]]
            obj = page["/Resources"]["/XObject"][args[0]]
            width, height = asset["dimensions"]
            require(offset == asset["offset"] and (obj["/Width"], obj["/Height"]) == (width, height),
                    f"Check source image or placement on page {folio}")
            matrix, transform = ops[index - 1]
            w, b, c, h = map(float, matrix[:4])
            require(transform == b"cm" and b == c == 0 and w > 0 and h > 0, "Unexpected photo transform")
            ppi = 72 * width / w
            require(ppi >= 300 and abs(ppi - 72 * height / h) < .1, f"Check image scale on page {folio}")
            if obj["/Filter"] == "/DCTDecode":
                require(sha256(obj.get_data()).hexdigest() == asset["sha256"], "Changed JPEG stream")
            else:
                with Image.open(asset["path"]) as image:
                    require(image.convert("RGB").tobytes() == obj.get_data(), "Changed image samples")
                    if "transparency" in image.info:
                        require(image.convert("RGBA").getchannel("A").tobytes()
                                == obj["/SMask"].get_object().get_data(), "Changed transparency")
            inspected.append(dict(asset, folio=folio, effective_ppi=round(ppi, 1)))
    require(sorted(a["title"] for a in inspected) == sorted(photos), f"Missing or repeated image in {story['id']}")
    return inspected


def review(args):
    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before exporting OSOC")
    from PIL import Image
    from pypdf import PdfReader

    issue = read_json("issues/000/issue.json")
    story = next(a for a in issue["articles"] if a["id"] == "osoc")
    first = story["page"]
    last = first + story["pages"] - 1
    lead = next(a for a in issue["articles"] if a.get("toc_group") == "projects")
    project = lead["page"] - lead.get("project_guide", {}).get("pages", 0)
    dest = out / "review"
    pdf = out / "blit-000.pdf"
    full = PdfReader(pdf, strict=True)
    assets = check_photos(full, story, read_json("issues/000/credits.json")["assets"])
    end = max(a["page"] + a["pages"] - 1 for a in issue["articles"] if a.get("toc_group") == "projects")
    readers = [audit_reader(full, issue, dest / name, start, last if start == first else end)
               for name, start in (("one-student-one-chip.pdf", first), ("project-spotlight.pdf", project))]
    facing = dest / "blit-000-facing.pdf"
    record = read_json(dest / "classroom-verification.json")
    require(record["pdf_sha256"] == info["pdf_sha256"] and record["outputs"][facing.name] == digest(facing),
            "Refresh the facing reader with classroom_review.py")
    pairs = sheets(issue)
    previews = {}
    with TemporaryDirectory(dir=out) as tmp:
        for n in range(first, last, 2):
            sheet = str(pairs.index((n, n + 1)) + 1)
            stem = Path(tmp) / f"{n}-{n+1}-300ppi"
            subprocess.run(["pdftoppm", "-singlefile", "-f", sheet, "-l", sheet, "-r", "300",
                            "-png", facing, stem], check=True)
            png = stem.with_suffix(".png")
            with Image.open(png) as im:
                require(abs(im.width - 336 * 300 / 25.4) < 1.1 and abs(im.height - 252 * 300 / 25.4) < 1.1,
                        f"Check preview dimensions for {png.name}")
            previews[png.name] = digest(png)
        require(digest(pdf) == info["pdf_sha256"], "Issue changed during export")
        for name in previews:
            replace(Path(tmp) / name, dest / name)
    sources = [s for s in issue["sources"] if story["id"] in s["used_in"]]
    write_json(dest / "osoc-source-inventory.json", dict(article=story, sources=sources, assets=assets))
    result = dict(pdf_sha256=info["pdf_sha256"], revision=info["revision"], readers=readers,
                  previews=previews, minimum_effective_ppi=min(a["effective_ppi"] for a in assets))
    write_json(dest / "osoc-verification.json", result)
    return dict(message=f"Verified OSOC and Project Spotlight readers and {len(previews)} spreads", **result)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--out-dir", type=Path)
    cli(p, review)
