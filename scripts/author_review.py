# SPDX-License-Identifier: MIT
"""Export the signed article profiles and a contact sheet of the printed bylines."""
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

from common import cli, compiler, digest, output_path, parser, read_json, write_json
from publish import replace
from structure import require
from team_review import links, jumps
from verify import verify


def handout(reader, rows, authors, path):
    from pypdf import PdfReader, PdfWriter

    writer = PdfWriter()
    folios = [row["page"] for row in rows]
    writer.append(reader, pages=[n-1 for n in folios], import_outline=False)
    for i, row in enumerate(rows):
        name = authors[row["author"]]["name"]
        writer.add_outline_item(f'{row["page"]:03}   {row["title"]}  /  {name}', i)
    writer.page_layout = "/SinglePage"
    writer.add_metadata({"/Title": "Blit 000 / Article authors", "/Author": "Blit Editorial Team",
                         "/Subject": "Editorial proof. Printed folios refer to the full issue."})
    writer.write(path)
    writer.close()
    part = PdfReader(path, strict=True)
    require(len(part.pages) == len(part.outline) == len(rows), "Check byline reader length")
    for n, page in zip(folios, part.pages):
        original = reader.pages[n-1]
        local = [folios.index(x)+1 for x in jumps(reader, original) if x in folios]
        require(links(original) == links(page) and jumps(part, page) == local
                and original.extract_text() == page.extract_text(), f"Check byline reader page {n}")


def band_box(image, page, number, form):
    """Measure the flat left inset. A matching paper colour can hide the lower edge."""
    pixels = 300 / 25.4
    left = round(16 * pixels)
    probe = round(221 * pixels)
    start = end = probe
    fill = image.getpixel((left + 5, probe))
    while start > 0 and image.getpixel((left + 5, start - 1)) == fill:
        start -= 1
    while end < image.height and image.getpixel((left + 5, end)) == fill:
        end += 1

    if image.getpixel((left - 5, probe)) == fill:
        # Use the filled frame under the top rule when the scan reaches the footer.
        top, bottom = frame_bounds(page, start / pixels, number)
        require(start <= probe < round(bottom * pixels) <= end + 1,
                f"Check author fill on page {number}")
        end = round(bottom * pixels)
        height = bottom - top
    else:
        height = (end - start) / pixels
    require(24 <= height <= 27 if form == "full" else 18 <= height <= 21,
            f"Check author bar on page {number}")
    return left, start - 4, left + round(136 * pixels), end


def frame_bounds(page, start_mm, number):
    """Find the unique 136 mm fill at the measured top of the byline in Typst's PDF."""
    found = []
    points = []
    scale = 25.4 / 72
    height = float(page.mediabox.height)

    def visit(op, args, matrix, _text_matrix):
        if op == b"m":
            points.clear()
        if op in (b"m", b"l"):
            a, b, c, d, e, f = matrix
            x, y = map(float, args)
            points.append(((a * x + c * y + e) * scale, (height - b * x - d * y - f) * scale))
        elif op == b"f" and len(points) == 4:
            (x0, y0), (x1, y1), (x2, y2), (x3, y3) = points
            if (x0 == x3 and x1 == x2 and y0 == y1 and y2 == y3
                    and abs(x0 - 16) < .02 and abs(x1 - 152) < .02
                    and abs(y0 - start_mm) < .25 and y0 < 221 < y2):
                found.append((y0, y2))
            points.clear()
        elif op != b"h":
            points.clear()

    page.extract_text(visitor_operand_before=visit)
    require(len(found) == 1, f"Check author frame on page {number}")
    return found[0]


def render(folder, tool, pdf, number, form, page=None):
    """Render one article opener and extract its measured byline for the contact sheet."""
    from PIL import Image

    target = folder / f"page-{number:03}"
    cmd = [tool, "-f", str(number), "-l", str(number), "-r", "300", "-singlefile",
           "-png", str(pdf), str(target)]
    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=90)
    require(proc.returncode == 0 and not proc.stderr, f"Check page {number}. {proc.stderr}")
    path = target.with_suffix(".png")
    if form:
        with Image.open(path) as image:
            image.crop(band_box(image, page, number, form)).save(folder / f"band-{number}.png")
    return path


def make_review(args):
    from pypdf import PdfReader

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before extracting bylines")
    issue = read_json("issues/000/issue.json")
    authors = {p["id"]: p for p in read_json("issues/000/people.json")["editors"]}
    rows = [dict(a, page=a["page"] + a.get("byline_offset", 0))
            for a in issue["articles"] if a["author"] in authors]
    directory = next(a for a in issue["articles"] if a["id"] == "people")
    tool = shutil.which("pdftoppm")
    require(tool, "Install Poppler to render the bylines")
    pdf = out / "blit-000.pdf"
    dest = out / "review"
    high = dest / "300ppi"
    high.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=out) as scratch:
        folder = Path(scratch)
        part = folder / "article-authors.pdf"
        reader = PdfReader(pdf, strict=True)
        handout(reader, rows, authors, part)
        pages = [render(folder, tool, pdf, directory["page"], None)]
        data = []
        for row in rows:
            person = authors[row["author"]]
            bio = person["bylines"][row["id"]]
            data.append(dict(article=row["id"], title=row["title"], page=row["page"],
                             author=person["id"], name=person["name"], role=person["role"],
                             organization=person["organization"], **bio))
            pages.append(render(folder, tool, pdf, row["page"], bio["format"],
                                reader.pages[row["page"] - 1]))
        table = folder / "bands.json"
        write_json(table, data)
        source = folder / "authors-overview.typ"
        shutil.copyfile("scripts/authors-overview.typ", source)
        image = folder / "authors-overview.png"
        proc = subprocess.run([str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
                               "--ignore-system-fonts", "--ignore-embedded-fonts", "--ppi", "167",
                               str(source), str(image)], capture_output=True, text=True, timeout=90)
        require(proc.returncode == 0 and not proc.stderr, f"Check author overview. {proc.stderr}")
        require(digest(pdf) == info["pdf_sha256"] and all(digest(k) == v for k, v in info["inputs"].items()),
                "Proof changed during author export")
        report = dict(revision=info["revision"], dirty=info["dirty"], pdf_sha256=info["pdf_sha256"],
                      openings=[a["page"] for a in rows], outputs={f.name: digest(f) for f in [part, image, *pages]})
        for path in pages:
            replace(path, high / path.name)
        for path in (part, image):
            replace(path, dest / path.name)
        write_json(dest / "author-profiles.json", dict(issue="000", profiles=data))
        write_json(dest / "author-verification.json", report)
    return dict(message=f"Verified {len(rows)} signed profiles in {dest}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
