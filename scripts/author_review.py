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


def render(folder, tool, pdf, number, form):
    """Measure the solid left inset, including the raised R1 panel above its credits."""
    from PIL import Image

    target = folder / f"page-{number:03}"
    cmd = [tool, "-f", str(number), "-l", str(number), "-r", "300", "-singlefile",
           "-png", str(pdf), str(target)]
    proc = subprocess.run(cmd, capture_output=True, text=True, timeout=90)
    require(proc.returncode == 0 and not proc.stderr, f"Check page {number}. {proc.stderr}")
    path = target.with_suffix(".png")
    if form:
        with Image.open(path) as image:
            pixels = 300 / 25.4
            x = round(16*pixels)
            start = end = round(221*pixels)
            fill = image.getpixel((x+5, start))
            while start > 0 and image.getpixel((x+5, start-1)) == fill:
                start -= 1
            while end < image.height and image.getpixel((x+5, end)) == fill:
                end += 1
            height = (end-start) / pixels
            require(24 <= height <= 27 if form == "full" else 18 <= height <= 21,
                    f"Check author bar on page {number}")
            image.crop((x, start-4, x+round(136*pixels), end)).save(folder / f"band-{number}.png")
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
        handout(PdfReader(pdf, strict=True), rows, authors, part)
        pages = [render(folder, tool, pdf, directory["page"], None)]
        data = []
        for row in rows:
            person = authors[row["author"]]
            bio = person["bylines"][row["id"]]
            data.append(dict(article=row["id"], title=row["title"], page=row["page"],
                             author=person["id"], name=person["name"], role=person["role"],
                             organization=person["organization"], **bio))
            pages.append(render(folder, tool, pdf, row["page"], bio["format"]))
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
