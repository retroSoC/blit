# SPDX-License-Identifier: MIT
"""Extract the illustrated In Brief section from a verified Issue 000 proof."""
from pathlib import Path
from tempfile import TemporaryDirectory

from common import cli, digest, output_path, parser, read_json, write_json
from pdfcheck import inspect_pdf
from picks_review import targets
from publish import replace
from structure import require
from verify import verify


def board_guides(issue):
    boards = next(a for a in issue["articles"] if a["id"] == "boards")
    sources = {s["id"]: s["url"] for s in issue["sources"]}
    return {boards["page"] + b["offset"]: sources[b["official"]]
            for b in boards["chapters"] if b["key"] in ("bpi", "k3")}


def handout(reader, issue, assets, path):
    from pypdf import PdfWriter
    from pypdf.generic import DictionaryObject, NameObject, TextStringObject

    story = next(a for a in issue["articles"] if a["id"] == "briefs")
    first = story["page"] - 1
    last = first + story["pages"]
    guides = board_guides(issue)
    # Only the in-memory reader is changed. The standalone PDF has no board directory.
    linked = set()
    for page in reader.pages[first:last]:
        for ref in page.get("/Annots", []):
            link = ref.get_object()
            if "/Dest" not in link:
                continue
            folio = reader.get_page_number(link["/Dest"][0].get_object()) + 1
            require(folio in guides, f"Unexpected In Brief destination {folio}")
            del link["/Dest"]
            link[NameObject("/A")] = DictionaryObject({
                NameObject("/S"): NameObject("/URI"), NameObject("/URI"): TextStringObject(guides[folio])
            })
            linked.add(folio)
    require(len(linked) == 2 and linked == guides.keys(), "Check both board links")

    notice = Path(assets["sp-notice"]["path"]).read_bytes()
    require(any(Path(name).name == "Apache-2.0.txt" and group == [notice]
                for name, group in reader.attachments.items()), "Check board image notice")
    lines = ["Blit / In Brief / Issue 000", "Original text and drawings by Blit Editorial Team",
             "CC BY 4.0 / https://creativecommons.org/licenses/by/4.0/",
             "The two board references retain their issue folios and open the official guides.", ""]
    for key in ("brief-usp", "pick-bpi", "pick-com"):
        item = assets[key]
        lines.extend([item["title"], item["credit_text"] + " / " + item["license"],
                      item["source_url"], item["license_url"], item["modifications"],
                      item.get("permission", "Board detail. See Apache-2.0.txt."), ""])
    notices = {"Apache-2.0.txt": notice, "In-Brief-credits.txt": "\n".join(lines).encode("utf-8")}
    writer = PdfWriter()
    writer.append(reader, pages=(first, last))
    for name, data in notices.items():
        writer.add_attachment(name, data)
    writer.add_metadata({"/Title": story["title"] + " | In Brief | Blit 000",
                         "/Author": issue["authors"][0]["credit"], "/Subject": "Editorial proof"})
    writer.write(str(path))
    return notices


def extract(args):
    from pypdf import PdfReader

    out = output_path("000", custom=args.out_dir)
    info, warnings = verify("000", out)
    require(not warnings, f"Resolve proof warnings before extraction: {warnings}")
    issue = read_json("issues/000/issue.json")
    assets = {a["id"]: a for a in read_json("issues/000/credits.json")["assets"]}
    story = next(a for a in issue["articles"] if a["id"] == "briefs")
    first = story["page"]
    last = first + story["pages"] - 1
    source = out / "blit-000.pdf"
    target = out / "review"
    target.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        path = Path(tmp) / "in-brief.pdf"
        notices = handout(PdfReader(source, strict=True), issue, assets, path)
        subset = PdfReader(path, strict=True)
        require({k: v[0] for k, v in subset.attachments.items()} == notices, "Changed news notices")
        full = inspect_pdf(source)["pages"]
        doc = inspect_pdf(path)
        require(len(doc["pages"]) == story["pages"] == 4 and
                doc["bookmarks"] == [(story["section"] + " / " + story["title"], 1)],
                "Check news pages and outline")
        guides = board_guides(issue)
        for n, page in enumerate(doc["pages"], first):
            old = full[n - 1]
            require(page["text"] == old["text"] and targets(page) ==
                    [guides.get(x, x) for x in targets(old)], f"Changed In Brief page {n}")
        require(digest(source) == info["pdf_sha256"], "Proof changed during extraction")
        report = dict(revision=info["revision"], source=info["pdf_sha256"], sha256=digest(path),
                      first=first, last=last, board_links=guides, notices=sorted(notices))
        replace(path, target / path.name)
        write_json(target / "in-brief-verification.json", report)
    return dict(message=f"Verified In Brief in {target}", **report)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--out-dir", type=Path)
    cli(options, extract)
