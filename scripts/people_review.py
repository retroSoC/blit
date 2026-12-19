# SPDX-License-Identifier: MIT
"""Extract the directory and submission guide from a verified public proof."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from publish import replace
from spotlight_review import bookmarks
from structure import require
from team_review import jumps, links, render_spread
from verify import verify


def check_excerpt(issue, full, part):
    entry = next(row for row in issue["articles"] if row["id"] == "people")
    start = entry["page"] - 1
    marks = {c["title"]: c["offset"] + 1 for c in entry["chapters"]}
    require(len(part.pages) == 2 and bookmarks(part) == marks, "Missing directory bookmarks")
    for offset, page in enumerate(part.pages):
        original = full.pages[start + offset]
        require(page.extract_text() == original.extract_text() and links(page) == links(original)
                and jumps(part, page) == jumps(full, original, start) == ([2] if offset == 0 else []),
                "Directory content or navigation changed during extraction")
    desk = issue["editorial"]
    require(links(part.pages[1]) == [issue["repository"], desk["contribute"], desk["corrections"]],
            "Check the repository, contribution and correction links")


def make_review(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve proof warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    entry = next(row for row in issue["articles"] if row["id"] == "people")
    start = entry["page"]
    pdf = out / "blit-000.pdf"
    full = PdfReader(pdf, strict=True)
    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        folder = Path(tmp)
        target = folder / "team-contributors.pdf"
        writer = PdfWriter()
        writer.append(full, pages=(start - 1, start + 1))
        writer.add_metadata({"/Title": "Team & Contributors / Write for Blit",
                             "/Author": "Blit Editorial Team", "/Subject": "Issue 000 / Editorial proof"})
        writer.write(str(target))
        check_excerpt(issue, full, PdfReader(target, strict=True))
        spread = render_spread(folder, start, info)
        require(info["pdf_sha256"] == digest(pdf) and
                all(digest(name) == sha for name, sha in info["inputs"].items()),
                "Source or proof changed during extraction")
        report = dict(revision=info["revision"], dirty=info["dirty"], pages=2, first=start,
                      proof_sha256=digest(pdf), excerpt_sha256=digest(target),
                      spread=spread.name, spread_sha256=digest(spread), spread_ppi=300)
        for file in (target, spread):
            replace(file, dest / file.name)
        write_json(dest / "people-verification.json", report)
    return dict(message=f"Verified the directory and submission guide in {dest}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
