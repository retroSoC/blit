# SPDX-License-Identifier: MIT
"""Check the six GCD plots and export the two-part ECC reader and print previews."""
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

from classroom_review import excerpt, sheets
from common import cli, digest, output_path, parser, read_json, write_json
from osoc_review import audit_reader
from publish import replace
from structure import require
from verify import verify


def check_plots(reader, story, assets):
    from PIL import Image

    plots = [a for a in assets if a["id"].startswith("run-") and story["id"] in a["used_in"]]
    checked = []
    for art in plots:
        folio = story["page"] + art["offset"]
        page = reader.pages[folio - 1]
        with Image.open(art["path"]) as image:
            width, height = image.size
            pixels = image.convert("RGB").tobytes()
        require((width, height) == (art["pixel_width"], art["pixel_height"]),
                f"Unexpected dimensions for {art['id']}")
        # The two layer views have identical dimensions. Match the actual samples.
        objects = page["/Resources"]["/XObject"]
        ops = page.get_contents().operations
        hits = []
        for i, (args, op) in enumerate(ops):
            if op != b"Do":
                continue
            obj = objects[args[0]]
            if ((obj.get("/Width"), obj.get("/Height")) != (width, height)
                    or obj.get_data() != pixels):
                continue
            matrix, transform = ops[i-1]
            w, b, c, h = map(float, matrix[:4])
            require(transform == b"cm" and b == c == 0 and w > 0 and h > 0,
                    f"Unexpected transform on page {folio}")
            ppi = 72 * width / w
            require(ppi >= 300 and abs(ppi - 72 * height / h) < .1,
                    f"Check plot scale on page {folio}")
            hits.append(round(ppi, 1))
        require(len(hits) == 1, f"Check {art['id']} pixels on page {folio}")
        checked.append(dict(id=art["id"], page=folio, effective_ppi=hits[0], sha256=art["sha256"]))
    require(len(checked) == 6, "Expected six GCD plots")
    return checked


def review(args):
    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve proof warnings before exporting ECC")
    from PIL import Image
    from pypdf import PdfReader

    dest = out / "review"
    issue = read_json("issues/000/issue.json")
    story = next(a for a in issue["articles"] if a["id"] == "ecc")
    start, length = story["page"], story["pages"]
    end = start + length - 1
    doc = PdfReader(out / "blit-000.pdf", strict=True)
    plots = check_plots(doc, story, read_json("issues/000/credits.json")["assets"])
    facing = dest / "blit-000-facing.pdf"
    record = read_json(dest / "classroom-verification.json")
    require(record["pdf_sha256"] == info["pdf_sha256"] and record["outputs"][facing.name] == digest(facing),
            "Refresh the facing reader with classroom_review.py")
    pairs = sheets(issue)
    previews = {}
    with TemporaryDirectory(dir=out) as tmp:
        work = Path(tmp)
        name = "ecos-chip-compiler.pdf"
        excerpt(doc, issue, start, end, story["title"], work / name)
        reader = audit_reader(doc, issue, work / name, start, end)
        overview = Image.new("RGB", (1640, 1860), "#d1ccc0")
        for j, n in enumerate(range(start, end, 2)):
            sheet = str(pairs.index((n, n+1)) + 1)
            stem = work / f"{n}-{n+1}-300ppi"
            subprocess.run(["pdftoppm", "-singlefile", "-f", sheet, "-l", sheet, "-r", "300",
                            "-png", facing, stem], check=True, timeout=100)
            png = stem.with_suffix(".png")
            with Image.open(png) as image:
                require(abs(image.width - 336*300/25.4) < 1.1 and abs(image.height - 252*300/25.4) < 1.1,
                        f"Check preview dimensions for {png.name}")
                image.thumbnail((800, 600))
                overview.paste(image, (10 + (j % 2)*820, 10 + (j // 2)*620))
            previews[png.name] = digest(png)
        overview.save(work / "ecc-overview.png")
        require(digest(out / "blit-000.pdf") == info["pdf_sha256"], "Issue changed during export")
        for file in (name, "ecc-overview.png", *previews):
            replace(work / file, dest / file)
    result = dict(pdf_sha256=info["pdf_sha256"], reader=reader, plots=plots, previews=previews)
    write_json(dest / "ecc-verification.json", result)
    return dict(message="Verified ECC excerpt, six plots and six spreads", **result)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, review)
