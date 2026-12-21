# SPDX-License-Identifier: MIT
"""Export Classroom readers and a vector PDF with the intended facing pages."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from pdfcheck import expected_marks
from publish import replace
from structure import require
from team_review import jumps
from verify import verify


def sheets(plan):
    """Treat covers and article lead-ins as single sheets, preserving every spread."""
    total = plan["expected_pages"]
    singles = {1, total, *(r["page"] - 1 for r in plan["articles"] if "prelude" in r)}
    result = []
    page = 1
    while page <= total:
        if page in singles:
            result.append((page,))
            page += 1
        else:
            require(page + 1 not in singles, f"Unpaired page before leaf {page + 1}")
            result.append((page, page + 1))
            page += 2
    return result


def urls(page):
    return [x.get_object()["/A"]["/URI"] for x in page.get("/Annots", []) if "/A" in x.get_object()]


def excerpt(source, plan, start, end, title, path):
    from pypdf import PdfReader, PdfWriter

    writer = PdfWriter()
    writer.append(source, pages=(start-1, end), import_outline=False)
    writer.add_metadata({"/Title": title, "/Subject": "Editorial proof with full issue folios"})
    writer.page_layout = "/SinglePage"
    for label, folio in expected_marks(plan):
        if start <= folio <= end:
            writer.add_outline_item(label, folio-start)
    writer.write(path)
    check = PdfReader(path, strict=True)
    require(len(check.pages) == end-start+1, "Review excerpt length")
    for i, page in enumerate(check.pages):
        old = source.pages[start-1+i]
        targets = [n-start+1 for n in jumps(source, old) if start <= n <= end]
        require(page.extract_text() == old.extract_text() and jumps(check, page) == targets
                and urls(page) == urls(old), f"Check excerpt page {i+1}")


def facing(source, plan, path):
    """Reuse the original PDF streams as forms. Move links and targets with each page."""
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import (ArrayObject, DecodedStreamObject, DictionaryObject,
                              FloatObject as Float, NameObject as Name, NumberObject)

    pairs = sheets(plan)
    width, height = map(float, source.pages[0].mediabox[2:])
    position = {}
    writer = PdfWriter()
    writer.page_layout = "/SinglePage"
    writer.add_metadata({"/Title": "Blit 000 / Facing pages", "/Subject": "Editorial proof"})
    for index, group in enumerate(pairs):
        writer.add_blank_page(width=width*len(group), height=height)
        for side, folio in enumerate(group):
            position[folio] = (index, side*width)

    def destinations(reader, group, original):
        result = []
        for n in group:
            for ref in reader.pages[n-1].get("/Annots", []):
                link = ref.get_object()
                if "/Dest" in link:
                    d = link["/Dest"]
                    target = reader.get_page_number(d[0].get_object())
                    sheet, x = position[target+1] if original else (target, 0)
                    result.append((sheet, round(float(d[2])+x, 2), round(float(d[3]), 2)))
                else:
                    result.append(str(link["/A"]["/URI"]))
        return result

    for index, group in enumerate(pairs):
        sheet = writer.pages[index]
        forms = DictionaryObject()
        annotations = ArrayObject()
        commands = []
        for folio in group:
            old = source.pages[folio-1]
            _, x = position[folio]
            stream = DecodedStreamObject()
            stream.set_data(old.get_contents().get_data())
            form = stream.flate_encode()
            form.update({Name("/Type"): Name("/XObject"), Name("/Subtype"): Name("/Form"),
                         Name("/BBox"): ArrayObject(map(Float, (0, 0, width, height))),
                         Name("/Resources"): old["/Resources"].clone(writer)})
            if "/Group" in old:
                form[Name("/Group")] = old["/Group"].clone(writer)
            key = Name(f"/Leaf{folio}")
            forms[key] = writer._add_object(form)
            commands.append(f"q 1 0 0 1 {x} 0 cm {key} Do Q")
            for ref in old.get("/Annots", []):
                old_link = ref.get_object()
                rect = ArrayObject(Float(float(v)+(0 if i % 2 else x)) for i,v in enumerate(old_link["/Rect"]))
                link = DictionaryObject({Name("/Type"): Name("/Annot"), Name("/Subtype"): Name("/Link"),
                                         Name("/Rect"): rect, Name("/Border"): ArrayObject([NumberObject(0)]*3)})
                if "/Dest" in old_link:
                    d = old_link["/Dest"]
                    require(d[1] == "/XYZ", "Unexpected link destination")
                    target = source.get_page_number(d[0].get_object()) + 1
                    page, left = position[target]
                    link[Name("/Dest")] = ArrayObject([writer.pages[page].indirect_reference, Name("/XYZ"),
                                                       Float(float(d[2])+left), Float(d[3]), Float(d[4])])
                else:
                    link[Name("/A")] = old_link["/A"].clone(writer)
                annotations.append(writer._add_object(link))
        body = DecodedStreamObject()
        body.set_data(("\n".join(commands)+"\n").encode("ascii"))
        sheet[Name("/Contents")] = writer._add_object(body)
        sheet[Name("/Resources")] = DictionaryObject({Name("/XObject"): forms})
        if annotations:
            sheet[Name("/Annots")] = annotations
    marks = [(title, position[n][0]) for title, n in expected_marks(plan)]
    for title, index in marks:
        writer.add_outline_item(title, index)
    for name, files in source.attachments.items():
        for contents in files:
            writer.add_attachment(name, contents)
    writer.write(path)

    pdf = PdfReader(path, strict=True)
    require(len(pdf.pages) == len(pairs) and [(m.title, pdf.get_destination_page_number(m))
            for m in pdf.outline] == marks, "Check sheet count and outline")
    require(dict(pdf.attachments) == dict(source.attachments), "Check license attachments")
    for i, group in enumerate(pairs):
        require(destinations(pdf, (i+1,), False) == destinations(source, group, True),
                f"Check links on sheet {i+1}")
        for n in group:
            form = pdf.pages[i]["/Resources"]["/XObject"][f"/Leaf{n}"]
            require(form.get_data() == source.pages[n-1].get_contents().get_data(), f"Check page {n}")
    return pairs


def review(args):
    from pypdf import PdfReader

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, "Resolve warnings before exporting Classroom")
    plan = read_json("issues/000/issue.json")
    rows = {row["id"]: row for row in plan["articles"]}
    start = rows["physical-design"]
    lesson = rows["classroom"]
    first = start["page"] - start["opener"]["pages"]
    last = lesson["page"] + lesson["pages"] - 1
    plate = lesson["page"] - 1
    pdf = out / "blit-000.pdf"
    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        folder = Path(tmp)
        reader = PdfReader(pdf, strict=True)
        excerpt(reader, plan, first, last, "Classroom", folder / "classroom-complete.pdf")
        excerpt(reader, plan, start["page"], plate-1, start["title"], folder / "building-a-city-in-miniature.pdf")
        excerpt(reader, plan, plate, last, lesson["title"], folder / "astar-map-and-lesson.pdf")
        pairs = facing(reader, plan, folder / "blit-000-facing.pdf")
        require(digest(pdf) == info["pdf_sha256"] and all(digest(p) == h for p,h in info["inputs"].items()),
                "PDF or inputs changed during Classroom review")
        report = dict(pdf_sha256=info["pdf_sha256"], sheets=pairs,
                      outputs={p.name: digest(p) for p in folder.iterdir()})
        for name in report["outputs"]:
            replace(folder / name, dest / name)
        write_json(dest / "classroom-verification.json", report)
    return dict(message=f"Verified {len(pairs)} sheets and three excerpts in {dest}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, review)
