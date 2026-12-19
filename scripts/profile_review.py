# SPDX-License-Identifier: MIT
"""Extract the verified Issue 000 profiles with their links, bookmarks and notice."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from spotlight_review import bookmarks
from publish import replace
from structure import require
from verify import verify


def urls(page):
    return [str(a.get_object()["/A"]["/URI"]) for a in page.get("/Annots", [])]


def dimensions(page):
    objects = page["/Resources"].get("/XObject", {})
    return [(item["/Width"], item["/Height"]) for key in objects
            if (item := objects[key]).get("/Subtype") == "/Image"]


def badge_origin(page):
    points = []

    def visit(text, cm, tm, font, size):
        if "Editor Recommendation" in text:
            x = tm[4] * cm[0] + tm[5] * cm[2] + cm[4]
            y = tm[4] * cm[1] + tm[5] * cm[3] + cm[5]
            points.append([round(v * 25.4 / 72, 2) for v in (x, float(page.mediabox.height) - y)])

    text = page.extract_text(visitor_text=visit)
    require(len(points) == 1 and "BLIT / 000" in " ".join(text.split())
            and "No sponsorship or affiliation." in text, "Check the profile header and disclosure")
    x, y = points[0]
    require(109 < x < 111 and 22 < y < 24, "Recommendation outside the top-right body slot")
    return points[0]


def make_review(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    profiles = [a for a in issue["articles"] if a["template"] == "brand-insert"]
    start = profiles[0]["page"] - 1
    end = profiles[-1]["page"] - 1 + profiles[-1]["pages"]
    require(all(p["pages"] == 4 for p in profiles) and end - start == 4 * len(profiles),
            "Expected consecutive four-page profiles")
    credits = {a["id"]: a for a in read_json("issues/000/credits.json")["assets"]}
    allocations = {
        0: ["k3-render", "k3-kit"], 1: ["k3-architecture"],
        2: ["v100-render"], 3: ["v100-architecture"],
        4: ["c950-render"], 5: ["c950-architecture"], 7: ["th1520"],
        8: ["ep-p4", "ep-p4-map"], 10: ["ep-s31", "ep-front"],
    }
    pdf = out / "blit-000.pdf"
    original = PdfReader(pdf, strict=True)
    notices = {Path(k).name: v[0] for k, v in original.attachments.items()}
    require(notices.get("Apache-2.0.txt") == Path(credits["sp-notice"]["path"]).read_bytes(),
            "Check the developer kit notice")
    require("Picks-notices.txt" in notices, "Missing annual photo credits")
    target = out / "review"
    target.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as scratch:
        copy = Path(scratch) / "commercial-profiles.pdf"
        writer = PdfWriter()
        writer.append(original, pages=(start, end))
        writer.add_metadata({"/Title": "Blit 000 / " + ", ".join(p["section"] for p in profiles),
                             "/Subject": "Editorial proof / Independent profiles"})
        for name, data in notices.items():
            writer.add_attachment(name, data)
        writer.write(str(copy))
        proof = PdfReader(copy, strict=True)
        marks = {a["section"] + " / " + a["title"]: a["page"] - start for a in profiles}
        require(len(proof.pages) == end - start and bookmarks(proof) == marks
                and {k: v[0] for k, v in proof.attachments.items()} == notices, "Incomplete profile excerpt")
        points, figures = [], []
        for pos, page in enumerate(proof.pages):
            src = original.pages[start + pos]
            number = start + pos + 1
            text = page.extract_text()
            require(src.extract_text() == text and urls(page) == urls(src)
                    and dimensions(src) == dimensions(page), f"Changed content on page {number}")
            points.append(badge_origin(page))
            for name in allocations.get(pos, []):
                rec = credits[name]
                require(rec["source_url"] in urls(page) and rec["credit_text"] in " ".join(text.split()),
                        f"Check visible credit and link for {name}")
                if name.startswith("ep-"):
                    require(rec["license_url"] in urls(page)
                            and rec["source_url"].encode() in notices["Picks-notices.txt"],
                            f"Check the board license and notices for {name}")
                if "dimensions" in rec:
                    require(tuple(rec["dimensions"]) in dimensions(page), f"Missing original size for {name}")
                figures.append(dict(id=name, page=number, source=rec["source_url"],
                                    sha256=rec["sha256"], dimensions=rec.get("dimensions")))
        require(all(pair == points[0] for pair in points), "Recommendation alignment changed")
        require(info["pdf_sha256"] == digest(pdf), "Proof changed during extraction")
        report = dict(schema_version=1, issue="000", revision=info["revision"], dirty=info["dirty"],
                      public_pdf_sha256=info["pdf_sha256"], profile_pdf_sha256=digest(copy),
                      pages=info["pages"], spreads=len(list((out / "spreads").glob("*.png"))),
                      core_files=len(info["outputs"]) + 1, start=start+1, end=end,
                      excerpt_bookmarks=marks, images=figures, notice_sha256=digest(credits["sp-notice"]["path"]),
                      badge_count=len(points), badge_text_origin_mm=points[0], warnings=warnings)
        replace(copy, target / copy.name)
        write_json(target / "verification.json", report)
    return dict(message=f"Checked {len(points)} profile pages in {target}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, make_review)
