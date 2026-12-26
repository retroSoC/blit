# SPDX-License-Identifier: MIT
"""Check the Studio reader, full-size screen plates and three print spreads."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from classroom_review import sheets, excerpt, urls, jumps
from common import cli, compiler, digest, output_path, parser, read_json, write_json
from osoc_review import audit_reader, check_photos
from pdfcheck import expected_marks
from publish import replace
from spotlight_review import bookmarks
from structure import require
from verify import verify


def inspect_art(reader, story):
    art = read_json("issues/000/credits.json")["assets"]
    shots = check_photos(reader, story, art)
    links = []
    first = story["page"]
    for n in range(first, first + story["pages"]):
        page = reader.pages[n - 1]
        text = page.extract_text()
        require("else {" not in text and "line-code(" not in text and "© ECOS Team" in text,
                f"Missing caption or typesetting artefact at {n}")
        links.append(dict(folio=n, internal=jumps(reader, page), external=urls(page)))
    for shot in shots:
        target = 25.4 * shot["dimensions"][0] / shot["print_mm"]
        require(abs(shot["effective_ppi"] - target) < .1,
                f"Unexpected print width for {shot['id']}")
    times = [a["time"] for a in shots if a["capture_kind"] == "video"]
    require(times == ["02:01", "02:07", "02:11"], "Check the order of the replay frames")
    return shots, links


def compile_plates(plates, timestamp, shots):
    from PIL import Image
    from pypdf import PdfReader

    args = [str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
            "--ignore-system-fonts", "--ignore-embedded-fonts", "--creation-timestamp",
            str(timestamp), "issues/000/studio-plates.typ", str(plates)]
    run = subprocess.run(args, text=True, capture_output=True, encoding="utf8", timeout=120)
    require(not run.returncode and not run.stderr, run.stderr)
    reader = PdfReader(plates, strict=True)
    require(len(reader.pages) == len(reader.outline) == len(shots) == 12, "Check Studio plate count")
    for page, shot in zip(reader.pages, shots):
        require({shot["reference_url"], shot["source_url"]} <= set(urls(page))
                and shot["credit_text"] in page.extract_text(), f"Credit for {shot['id']}")
        ops = page.get_contents().operations
        images = [page["/Resources"]["/XObject"][args[0]] for args, op in ops if op == b"Do"]
        require(len(images) == 1, "One image per Studio plate")
        with Image.open(shot["path"]) as im:
            obj = images[0]
            require(im.size == (obj["/Width"], obj["/Height"])
                    and im.convert("RGB").tobytes() == obj.get_data(),
                    f"Changed source pixels for {shot['id']}")
    return dict(file=plates.name, pages=len(reader.pages), sha256=digest(plates))


def make_review(args):
    from PIL import Image
    from pypdf import PdfReader

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before exporting Studio")
    issue = read_json("issues/000/issue.json")
    story = next((a for a in issue["articles"] if a["id"] == "studio"), None)
    require(story is not None, "The selected issue has no Studio article")
    first = story["page"]
    end = first + story["pages"] - 1
    pdf = out / "blit-000.pdf"
    reader = PdfReader(pdf, strict=True)
    dest = out / "review"
    require(bookmarks(reader) == dict(expected_marks(issue)), "Check the outline")
    art, links = inspect_art(reader, story)
    face = dest / "blit-000-facing.pdf"
    pairs = sheets(issue)
    card = read_json(dest / "classroom-verification.json")
    require(card["pdf_sha256"] == info["pdf_sha256"] and card["outputs"][face.name] == digest(face),
            "Refresh the facing reader with classroom_review.py")
    subset = "ecos-studio.pdf"
    previews = {}
    overview = Image.new("RGB", (1290, 3 * 986 + 20), "#dae2f1")
    with TemporaryDirectory(dir=out) as tmp:
        work = Path(tmp)
        excerpt(reader, issue, first, end, "ECOS Studio / Blit 000", work / subset)
        audit = audit_reader(reader, issue, work / subset, first, end)
        plates = compile_plates(work / "studio-plates.pdf", info["timestamp"], art)
        for i, n in enumerate(range(first, end, 2)):
            sheet = str(pairs.index((n, n + 1)) + 1)
            stem = work / f"{n}-{n+1}-300ppi"
            subprocess.run(["pdftoppm", "-singlefile", "-f", sheet, "-l", sheet, "-r", "300",
                            "-png", face, stem], check=True, timeout=120)
            png = stem.with_suffix(".png")
            with Image.open(png) as im:
                require(abs(im.width - 336 * 300 / 25.4) < 1.1 and abs(im.height - 252 * 300 / 25.4) < 1.1,
                        f"Check preview dimensions for {png.name}")
                previews[png.name] = dict(px=list(im.size), sha256=digest(png))
                im.thumbnail((1250, 938), Image.Resampling.LANCZOS)
                overview.paste(im, (20, 20 + 986 * i))
        overview.save(work / "studio-overview.png")
        require(digest(pdf) == info["pdf_sha256"], "Proof changed during review")
        for name in (subset, plates["file"], "studio-overview.png", *previews):
            replace(work / name, dest / name)
    summary = dict(proof_sha256=info["pdf_sha256"], reader=audit, plates=plates, previews=previews,
                   links=links, pdf_objects_verified=len(art), minimum_ppi=min(a["effective_ppi"] for a in art))
    write_json(dest / "studio-images.json", art)
    write_json(dest / "studio-verification.json", summary)
    return dict(message=f"Verified {len(art)} images, plates, reader and three spreads", **summary)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--out-dir", type=Path)
    cli(p, make_review)
