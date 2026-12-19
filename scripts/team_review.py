# SPDX-License-Identifier: MIT
"""Verify the two public founders pages and export a linked excerpt and high-resolution spread."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from common import cli, compiler, digest, output_path, parser, read_json, write_json
from spotlight_review import bookmarks
from structure import require
from verify import verify


def links(page):
    return [str(a.get_object()["/A"]["/URI"]) for a in page.get("/Annots", [])]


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


def make_review(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    article = next(a for a in issue["articles"] if a["id"] == "ecos-team")
    author = next(a["credit"] for a in issue["authors"] if a["id"] == article["author"])
    start = article["page"]
    pdf = out / "blit-000.pdf"
    full = PdfReader(pdf, strict=True)
    credits = {a["id"]: a for a in read_json("issues/000/credits.json")["assets"]}
    sources = {s["url"] for s in issue["sources"] if article["id"] in s["used_in"]}
    allocation = (("team-shuttle",), ("team-student", "team-collaboration", "team-compiler"))
    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        folder = Path(tmp)
        target = folder / "ecos-team.pdf"
        writer = PdfWriter()
        writer.append(full, pages=(start - 1, start + 1))
        writer.add_metadata({"/Title": "ECOS Team / Blit 000", "/Author": author,
                             "/Subject": "Founders / Editorial proof"})
        writer.write(str(target))
        part = PdfReader(target, strict=True)
        require(len(part.pages) == 2 and bookmarks(part) == {"Founders / ECOS Team": 1},
                "Check the founders excerpt and bookmark")
        require(sources <= set(links(part.pages[0]) + links(part.pages[1])), "Missing founders resource")
        figures = []
        for i, ids in enumerate(allocation):
            page = part.pages[i]
            original = full.pages[start - 1 + i]
            text = page.extract_text()
            require(original.extract_text() == text and links(original) == links(page),
                    f"Changed text or links on founders leaf {i+1}")
            require(author in text and "Editor Recommendation" not in text, "Check founders byline")
            actual = sorted(im.image.size for im in page.images)
            expected = []
            for name in ids:
                item = credits[name]
                require(item["source_url"] in links(page) and item["creator"] == author and
                        info["inputs"][item["path"]] == item["sha256"], f"Check attribution for {name}")
                expected.append((item["pixel_width"], item["pixel_height"]))
                figures.append(dict(id=name, page=start+i, source=item["source_url"], sha256=item["sha256"]))
            require(actual == sorted(expected), "Check original image dimensions")
        spread = render_spread(folder, start, info)
        require(digest(pdf) == info["pdf_sha256"] and
                all(digest(path) == sha for path, sha in info["inputs"].items()), "Inputs changed during review")
        result = dict(schema_version=1, issue="000", revision=info["revision"], dirty=info["dirty"],
                      scope="public-proof", first_page=start, pages=2, issue_pages=info["pages"],
                      proof_sha256=info["pdf_sha256"], excerpt_sha256=digest(target),
                      spread_sha256=digest(spread), spread_ppi=300, figures=figures, warnings=warnings)
        for path in (target, spread):
            path.replace(dest / path.name)
        write_json(dest / "ecos-team-verification.json", result)
    return dict(message=f"Verified founders spread in {dest}", **result)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
