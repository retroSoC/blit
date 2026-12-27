# SPDX-License-Identifier: MIT
"""Export the local Factory article, screen companion and exact print spreads."""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess

from common import compiler, cli, parser, output_path, digest, read_json, write_json
from classroom_review import sheets, excerpt, urls, jumps
from osoc_review import audit_reader
from spotlight_review import bookmarks
from pdfcheck import expected_marks
from structure import require
from asset_records import kind
from verify import verify
from publish import replace


def audit_images(reader, records, first=1, plates=False):
    from PIL import Image

    indexed = {a["title"]: a for a in records}
    found = []
    for index in range(len(records) if plates else 10):
        page = reader.pages[first + index - 1]
        ops = page.get_contents().operations
        for i, (names, op) in enumerate(ops):
            if op != b"Do":
                continue
            obj = page["/Resources"]["/XObject"][names[0]]
            if obj.get("/Subtype") == "/Form":
                continue
            alt, tag = ops[i - 3]
            require(tag == b"BDC" and alt[1].get("/Alt") in indexed, "Unidentified Factory publication image")
            a = indexed[alt[1]["/Alt"]]
            require(obj.get("/Subtype") == "/Image" and {a["source_url"], a["reference_url"]} <= set(urls(page))
                    and "ECOS Team" in page.extract_text(), f"Check credit for {a['id']}")
            require(records[index] == a if plates else index == a["offset"], "Image order changed")
            src = Path(a["path"])
            require(digest(src) == a["sha256"], f"Changed input for {a['id']}")
            with Image.open(src) as im:
                require(im.size == (obj["/Width"], obj["/Height"]) == tuple(a["dimensions"]), "Sample size changed")
                require(im.convert("RGB").tobytes() == obj.get_data(), f"Pixel mismatch for {a['id']}")
                if "/SMask" in obj:
                    require(im.convert("RGBA").getchannel("A").tobytes() == obj["/SMask"].get_object().get_data(),
                            f"Mask mismatch for {a['id']}")
                elif "A" in im.getbands():
                    require(im.getchannel("A").getextrema() == (255, 255), "Lost transparency")
            matrix, transform = ops[i - 1]
            w, b, c, h, x, y = map(float, matrix)
            require(transform == b"cm" and w > 0 and h > 0 and b == c == 0 and min(x, y) > 0
                    and x + w <= float(page.mediabox.width) and y + h <= float(page.mediabox.height),
                    "Image boundary error")
            resolution = 72 * a["dimensions"][0] / w
            require(abs(resolution - 72 * a["dimensions"][1] / h) < .05, "Image aspect ratio changed")
            if not plates:
                require(resolution >= 300 and abs(w * 25.4 / 72 - a["print_mm"]) < .01, "Check magazine scale")
            found.append(dict(a, folio=first+index, pdf_pixels_equal=True, effective_ppi=round(resolution, 2),
                              display_mm=[round(t * 25.4 / 72, 3) for t in (w, h)]))
    require([a["id"] for a in found] == [a["id"] for a in records], "Check all Factory image uses")
    return found


def review(args):
    from pypdf import PdfReader
    from PIL import Image

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before exporting Factory")
    assets = [a for a in read_json("issues/000/credits.json")["assets"] if "factory" in a["used_in"]]
    views = sorted(assets, key=lambda a: a["offset"])
    require(len(views) == 23 and all(kind(a) == "release" and a["creator"] == "ECOS Team" for a in views),
            "Check all ECOS views and original credits")
    plan = read_json("issues/000/issue.json")
    articles = {a["id"]: a for a in plan["articles"]}
    article = articles["factory"]
    first = article["page"]
    last = first + article["pages"] - 1
    pdf = out / "blit-000.pdf"
    source = PdfReader(pdf, strict=True)
    marks = bookmarks(source)
    require(marks == dict(expected_marks(plan)), "Check full outline")
    raw = audit_images(source, views, first)
    dest = out / "review"
    face = dest / "blit-000-facing.pdf"
    previous = read_json(dest / "classroom-verification.json")
    pairs = sheets(plan)
    require(previous["pdf_sha256"] == info["pdf_sha256"]
            and previous["outputs"][face.name] == digest(face), "Refresh the facing reader")
    links = {str(i): dict(internal=jumps(source, p), external=urls(p)) for i, p in enumerate(source.pages, 1)}
    plate = articles["classroom"]["page"] - 1
    require((plate,) in pairs and len(pairs) == (info["pages"] + 3) // 2, "Check the standalone A* plate")
    require(not any("IP Library" in name for name in marks), "Keep IP Library within Factory")
    for leaf, target in [(first-1, first), (first, first-1), (first+1, first+2),
                         (first+4, first+5), (first+5, first+6), (last, last+1)]:
        require(target in links[str(leaf)]["internal"], f"Check handoff at {leaf}")
    readers, previews = [], {}
    with TemporaryDirectory(dir=out) as temp:
        work = Path(temp)
        sub = work / "ecos-factory.pdf"
        excerpt(source, plan, first, last, "ECOS Factory / Blit 000", sub)
        readers.append(audit_reader(source, plan, sub, first, last))
        audit_images(PdfReader(sub, strict=True), views)
        companion = work / "factory-plates.pdf"
        run = subprocess.run([str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
                              "--ignore-system-fonts", "--ignore-embedded-fonts", "--creation-timestamp",
                              str(info["timestamp"]), "issues/000/factory-plates.typ", str(companion)],
                             capture_output=True, text=True, encoding="utf8", timeout=150)
        require(not run.returncode and not run.stderr, run.stderr)
        album = PdfReader(companion, strict=True)
        require(len(album.pages) == len(views) and [a.title for a in album.outline] == [a["title"] for a in raw],
                "Check the screen and silicon companion")
        audit_images(album, views, plates=True)
        readers.append(dict(file=companion.name, sha256=digest(companion), pages=len(views), verified_objects=len(views)))
        summary = Image.new("RGB", (1344, 4956), "#cdd4e6")
        for j, n in enumerate(range(first, last, 2)):
            seq = str(pairs.index((n, n+1)) + 1)
            prefix = work / f"{n}-{n+1}-300ppi"
            subprocess.run(["pdftoppm", "-singlefile", "-f", seq, "-l", seq, "-r", "300",
                            "-png", face, prefix], check=True, timeout=180)
            target = prefix.with_suffix(".png")
            with Image.open(target) as im:
                require(im.size == (3969, 2977), f"Check {target.name}")
                previews[target.name] = dict(sha256=digest(target), px=list(im.size))
                im.thumbnail((1296,972), Image.Resampling.LANCZOS)
                summary.paste(im, (24, 16+j*988))
        summary.save(work / "factory-overview.png")
        require(digest(pdf) == info["pdf_sha256"], "Proof changed during export")
        for name in (sub.name, companion.name, *previews, "factory-overview.png"):
            replace(work / name, dest / name)
    result = dict(scope="ECOS Factory editorial proof", readers=readers, previews=previews,
                  pdf_sha256=info["pdf_sha256"], pages=info["pages"], bookmarks=marks, sheets=len(pairs),
                  links=links, minimum_ppi=min(a["effective_ppi"] for a in raw),
                  raster_objects=len(raw), original_drawings=0, internal=sum(len(a["internal"]) for a in links.values()),
                  external=sum(len(a["external"]) for a in links.values()))
    write_json(dest / "factory-images.json", raw)
    write_json(dest / "factory-verification.json", result)
    return dict(message="Verified the local Factory reader, companion and five spreads",
                pdf_sha256=info["pdf_sha256"], images=len(raw), minimum_ppi=result["minimum_ppi"])


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--out-dir", type=Path)
    cli(p, review)
