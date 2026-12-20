# SPDX-License-Identifier: MIT
"""Export the eight opening pairs from a verified public Issue 000."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from pdfcheck import inspect_pdf
from publish import replace
from structure import require
from team_review import render_spread
from verify import verify


def handout(source, issue, path):
    """Keep the printed issue folios and live source credits in a spread-only PDF."""
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import ArrayObject, NameObject

    rows = [a for a in issue["articles"] if "opener" in a]
    require(len(rows) == 8, "Expected eight department openers")
    reader = PdfReader(source, strict=True)
    writer = PdfWriter()
    writer.page_layout = "/TwoPageLeft"
    writer.add_metadata({"/Title": "Blit 000 / Section openings", "/Author": issue["authors"][0]["credit"],
                         "/Subject": "Editorial proof. Folios and article numbers refer to the full magazine."})
    original = inspect_pdf(source)["pages"]
    expected = []
    marks = []
    for row in rows:
        first = row["page"] - row["opener"]["pages"]
        marks.append((row["section"], len(expected) + 1))
        for n in (first, first + 1):
            page = reader.pages[n-1]
            # This reader belongs only to the excerpt. Body links point outside it.
            if "/Annots" in page:
                page[NameObject("/Annots")] = ArrayObject(
                    ref for ref in page["/Annots"] if "/Dest" not in ref.get_object())
            writer.add_page(page)
            expected.append(original[n-1])
        writer.add_outline_item(row["section"], len(expected) - 2)
    writer.write(str(path))
    doc = inspect_pdf(path)
    require(doc["bookmarks"] == marks and len(doc["pages"]) == len(expected), "Check opener order")
    for old, new in zip(expected, doc["pages"]):
        require(old["text"] == new["text"] and new["links"] == [a for a in old["links"] if "url" in a],
                "Check opener text or source links")
    return rows


def extract(args):
    from PIL import Image

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve proof warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    source = out / "blit-000.pdf"
    target = out / "review"
    target.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        work = Path(tmp)
        pdf = work / "section-openers.pdf"
        rows = handout(source, issue, pdf)
        overview = work / "openers-overview.png"
        contact = Image.new("RGB", (3062, 4598), "#e8e7e3")
        files = [pdf, overview]
        for i, row in enumerate(rows):
            start = row["page"] - 2
            path = render_spread(work, start, info)
            files.append(path)
            with Image.open(path) as pair:
                pair.thumbnail((1480, 1110), Image.Resampling.LANCZOS)
                contact.paste(pair, (37 + i % 2 * 1508, 37 + i // 2 * 1138))
        contact.save(overview)
        require(digest(source) == info["pdf_sha256"], "Source changed during extraction")
        report = dict(revision=info["revision"], source=info["pdf_sha256"],
                      openings=[dict(section=a["section"], first=a["page"]-2, story=a["page"],
                                     assets=a["opener"]["art"]) for a in rows],
                      files={p.name: digest(p) for p in files})
        for p in files:
            replace(p, target / p.name)
        write_json(target / "openers-verification.json", report)
    return dict(message=f"Verified eight pairs in {target}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, extract)
