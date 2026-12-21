# SPDX-License-Identifier: MIT
"""Export the two linked ECOS readers and the seven new spreads from a verified public proof."""
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from publish import replace
from spotlight_review import bookmarks
from structure import require
from team_review import jumps, links
from verify import verify


def excerpt(reader, start, stop, path, title):
    """Use 1-based inclusive folios. Keep every bookmark and relative story link."""
    from pypdf import PdfReader, PdfWriter

    writer = PdfWriter()
    writer.append(reader, pages=(start - 1, stop))
    writer.page_layout = "/TwoPageLeft"
    writer.add_metadata({"/Title": title + " / Blit 000", "/Author": "ECOS Team",
                         "/Subject": "Editorial proof. Printed folios refer to the full magazine."})
    writer.write(path)
    writer.close()
    part = PdfReader(path, strict=True)
    expected = {name: n - start + 1 for name, n in bookmarks(reader).items() if start <= n <= stop}
    require(len(part.pages) == stop - start + 1 and bookmarks(part) == expected, "Check excerpt bookmarks")
    for i, page in enumerate(part.pages, start):
        original = reader.pages[i - 1]
        require(page.extract_text() == original.extract_text() and links(page) == links(original)
                and jumps(part, page) == jumps(reader, original, start - 1), f"Check excerpt page {i}")
    return dict(first=start, last=stop, bookmarks=expected, sha256=digest(path))


def render(pdf, folder, start, stop):
    from PIL import Image

    tool = shutil.which("pdftoppm")
    require(tool, "Install Poppler for the 300 ppi milestone review")
    prefix = folder / "page"
    run = subprocess.run([tool, "-r", "300", "-f", str(start), "-l", str(stop),
                          "-png", str(pdf), str(prefix)], capture_output=True, text=True, timeout=180)
    require(run.returncode == 0 and not run.stderr, f"Check the milestone render. {run.stderr}")
    pages = {int(p.stem.split("-")[-1]): p for p in folder.glob("page-*.png")}
    require(sorted(pages) == list(range(start, stop + 1)), "Missing milestone render")
    files = []
    for n in range(start, stop + 1, 2):
        with Image.open(pages[n]) as left, Image.open(pages[n + 1]) as right:
            require(left.size == right.size and abs(left.width - 168 * 300 / 25.4) <= 1
                    and abs(left.height - 252 * 300 / 25.4) <= 1, "Check milestone trim")
            if n == start:
                files.append(folder / "timeline-300ppi.png")
                left.save(files[-1], dpi=(300, 300))
            pair = Image.new("RGB", (left.width * 2, left.height))
            pair.paste(left)
            pair.paste(right, (left.width, 0))
            files.append(folder / f"{n:02}-{n+1:02}-300ppi.png")
            pair.save(files[-1], dpi=(300, 300))
    return files


def make_review(args):
    from pypdf import PdfReader

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before extraction")
    issue = read_json("issues/000/issue.json")
    rows = {a["id"]: a for a in issue["articles"]}
    story = rows["ecos-milestones"]
    start, stop = story["page"], story["page"] + story["pages"] - 1
    history = read_json("issues/000/milestones.json")
    art = [a for a in read_json("issues/000/credits.json")["assets"] if story["id"] in a["used_in"]]
    pdf = out / "blit-000.pdf"
    reader = PdfReader(pdf, strict=True)
    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as temp:
        folder = Path(temp)
        readers = {}
        for name, first, title in (("ecos-milestones.pdf", start, story["title"]),
                                   ("ecos-team-complete.pdf", rows["ecos-team"]["page"], "ECOS Team and Milestones")):
            readers[name] = excerpt(reader, first, stop, folder / name, title)
        files = render(pdf, folder, start, stop)
        report = dict(revision=info["revision"], dirty=info["dirty"], pdf_sha256=info["pdf_sha256"],
                      excerpts=readers, images={p.name: digest(p) for p in files})
        require(digest(pdf) == info["pdf_sha256"] and
                all(digest(path) == sha for path, sha in info["inputs"].items()), "Review inputs changed")
        for path in files + [folder / name for name in readers]:
            replace(path, dest / path.name)
        write_json(dest / "milestones-sources.json", dict(first=start, history=history, assets=art))
        write_json(dest / "milestones-verification.json", report)
    return dict(message=f"Verified ECOS timeline and linked excerpts in {dest}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
