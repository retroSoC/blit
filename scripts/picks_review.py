# SPDX-License-Identifier: MIT
"""Extract the public annual guide without losing cross-references or disclosures."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from pdfcheck import inspect_pdf
from publish import replace
from structure import require
from verify import verify


def targets(page):
    return [link.get("url", link.get("page")) for link in page["links"]]


def check_guide(full, excerpt, first, last):
    pages = excerpt["pages"]
    require(len(pages) == last - first + 1, "Wrong excerpt length")
    marks = [(name, n - first + 1) for name, n in full["bookmarks"] if first <= n <= last]
    # The full outline has already been checked against issue.json by verify().
    require(marks and marks == excerpt["bookmarks"], "Wrong guide outline")
    internal = external = 0
    for n, page in enumerate(pages, first):
        old = full["pages"][n - 1]
        require(page["text"] == old["text"], f"Text changed on page {n}")
        expected = []
        for dest in targets(old):
            if isinstance(dest, int):
                require(first <= dest <= last, f"Link outside the guide on page {n}")
                dest -= first - 1
                internal += 1
            else:
                external += 1
            expected.append(dest)
        require(targets(page) == expected, f"Broken guide navigation on page {n}")
    return dict(bookmarks=marks, internal_links=internal, external_links=external)


def extract(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve proof warnings before extraction: {warnings}")
    plan = {a["id"]: a for a in read_json("issues/000/issue.json")["articles"]}
    first = plan["annual-picks"]["page"]
    last = plan["credits"]["page"] - 1
    source = out / "blit-000.pdf"
    reader = PdfReader(source, strict=True)
    notices = {Path(k).name: v[0] for k, v in reader.attachments.items()}
    require(set(notices) == {"Apache-2.0.txt", "Picks-notices.txt"}, "Check image notices")
    target = out / "review"
    target.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        part = Path(tmp) / "riscv-picks-2026.pdf"
        writer = PdfWriter()
        writer.append(reader, pages=(first - 1, last))
        for name, content in notices.items():
            writer.add_attachment(name, content)
        writer.add_metadata({"/Title": "Blit Picks 2026 | RISC-V Chips & Boards",
                             "/Author": "Blit Editorial Team", "/Subject": "Issue 000 | Editorial proof"})
        writer.write(str(part))
        subset = PdfReader(part, strict=True)
        require({k: v[0] for k, v in subset.attachments.items()} == notices, "Image rights changed")
        results = check_guide(inspect_pdf(source), inspect_pdf(part), first, last)
        require(info["pdf_sha256"] == digest(source), "Proof changed during extraction")
        report = dict(first=first, last=last, pages=len(subset.pages), source=info["pdf_sha256"],
                      sha256=digest(part), revision=info["revision"], dirty=info["dirty"], **results)
        replace(part, target / part.name)
        write_json(target / "picks-verification.json", report)
    return dict(message=f"Verified annual guide in {target}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, extract)
