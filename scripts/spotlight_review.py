# SPDX-License-Identifier: MIT
"""Check the Project Spotlight articles and extract the stories and original R1 plates."""
from hashlib import sha256
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from common import cli, compiler, digest, parser, output_path, read_json, write_json
from pdfcheck import frame_bounds, inspect_pdf, planned_links, single_entry_index, toc_targets
from publish import replace
from structure import records, require
from verify import verify


def vector_pages(reader, start, count, *, author_photo=None):
    """For R1 only, bind the writer portrait to the first article leaf and its own box."""
    for i in range(start - 1, start - 1 + count):
        page = reader.pages[i]
        if not author_photo or i != start - 1:
            require(not page.images.keys(), f"Unexpected PDF image on page {i+1}")
            continue
        keys = list(page.images.keys())
        require(len(keys) == 1 and isinstance(keys[0], str), "Expected only the R1 author portrait")
        name = keys[0]
        photo = page["/Resources"]["/XObject"][name]
        require(photo["/Filter"] == "/DCTDecode" and (photo["/Width"], photo["/Height"]) == (460, 460)
                and sha256(photo.get_data()).hexdigest() == author_photo["sha256"],
                "R1 portrait differs from the approved JPEG")
        ops = page.get_contents().operations
        draws = [n for n, (args, op) in enumerate(ops) if op == b"Do" and args[0] == name]
        require(len(draws) == 1 and draws[0] >= 3, "Unexpected repeated R1 portrait")
        n = draws[0]
        matrix, step = ops[n-1]
        tag, mark = ops[n-3]
        require(step == b"cm" and mark == b"BDC" and tag[1].get("/Alt") == author_photo["title"],
                "Expected the tagged author avatar in the byline")
        a, b, c, d, x, y = [float(v)*25.4/72 for v in matrix]
        require(abs(a - 15) < .02 and abs(d - 15) < .02 and b == c == 0 and abs(x - 19) < .02,
                "Portrait must stay inside the R1 byline")
        # Measure the 2.25 mm compact inset from the actual credit box.
        # An inline figure credit changes the box position on the page.
        portrait_top = float(page.mediabox.height) * 25.4 / 72 - y - d
        top, bottom = frame_bounds(page, portrait_top - 2.25, i + 1)
        require(abs(portrait_top - top - 2.25) < .02 and
                abs(bottom - portrait_top - d - 2.25) < .02,
                "Portrait must stay inside the R1 byline")
        links = [v.get_object() for v in page["/Annots"]
                 if v.get_object().get("/A", {}).get("/URI") == author_photo["source_url"]]
        require(len(links) == 3 and author_photo["credit_text"] in page.extract_text(),
                "Missing GitHub portrait, name or credit link")


def bookmarks(reader):
    def entries(nodes):
        for item in nodes:
            if isinstance(item, list):
                yield from entries(item)
            else:
                yield item.title, reader.get_destination_page_number(item) + 1
    return dict(entries(reader.outline))


def check_pdk(reader, issue, assets, *, start=None):
    """Bind each approved JPEG stream and its printed credit to the original post."""
    kit = next(row for row in issue["articles"] if row["id"] == "ics55")
    post = next(s["url"] for s in issue["sources"] if s["id"] == "ics55-post")
    for n, key in enumerate(("ics55-hero", "ics55-overview"), start or kit["page"]):
        asset = assets[key]
        page = reader.pages[n-1]
        pictures = [obj.get_object() for obj in page["/Resources"]["/XObject"].values()
                    if obj.get_object()["/Subtype"] == "/Image"]
        require(len(pictures) == 1, f"Expected one original on page {n}")
        image = pictures[0]
        require(image["/Filter"] == "/DCTDecode"
                and (image["/Width"], image["/Height"]) == (asset["pixel_width"], asset["pixel_height"])
                and sha256(image.get_data()).hexdigest() == asset["sha256"],
                f"Changed ICsprout image on page {n}")
        links = [a.get_object().get("/A", {}).get("/URI") for a in page["/Annots"]]
        require(post in links and asset["credit_text"] in " ".join(page.extract_text().split()),
                f"Missing ICsprout source or credit on page {n}")


def make_review(args):
    from pypdf import PdfReader, PdfWriter

    out = output_path("000", custom=args.out_dir)
    source = Path("issues/000/articles/retrosoc")
    info, warnings = verify("000", out)
    require(not warnings, f"Check warnings before extracting: {warnings}")
    spec = read_json(source / "spotlight.json")
    issue, active, _ = records("000", "public")
    by_id = {a["id"]: a for a in active}
    for item in spec["figures"]:
        release = by_id["retrosoc-" + item["id"]]
        item["asset_id"] = release["id"]
        item["release_url"] = release["source_url"]
        for key in ("title", "creator", "sha256", "size_bytes", "license", "license_url",
                    "release_tag", "download_url", "path"):
            item[key] = release[key]
    row = next(a for a in issue["articles"] if a["id"] == "retrosoc")
    start, count = row["page"], row["pages"]
    pdf = out / "blit-000.pdf"
    original = PdfReader(pdf, strict=True)
    check_pdk(original, issue, by_id)
    kit = next(a for a in issue["articles"] if a["id"] == "ics55")
    editors = read_json("issues/000/people.json")["editors"]
    writer_profile = next((p for p in editors if p["id"] == row["author"]), None)
    avatar = by_id[writer_profile["avatar"]] if writer_profile and writer_profile.get("avatar") else None
    vector_pages(original, start, count, author_photo=avatar)
    nav = {k: v for k, v in bookmarks(original).items() if start <= v < start + count}
    require(nav == {c["title"]: start+c["offset"] for c in row["chapters"]},
            f"Check R1 chapter bookmarks: {nav}")
    pages = inspect_pdf(pdf)["pages"]
    require(row["in_toc"] and toc_targets(pages) == planned_links(issue)
            and toc_targets(pages).count(start) == (1 if single_entry_index(issue) else 2),
            "Check the R1 contents entry")
    chapter = pages[start-1:start-1+count]
    require(all(not p["outside"] and spec["credit"] in p["text"] for p in chapter),
            "Missing page credit or misplaced text in R1")
    url = spec["repository"] + "/blob/" + spec["commit"] + "/"
    inventory = {**spec, "issue": "000", "start": start, "pdf_sha256": info["pdf_sha256"]}
    for i, figure in enumerate(inventory["figures"], 1):
        label = f"Fig. {i:02}"
        figure["figure"] = label
        figure["source_url"] = url + figure["source"]
        hits = [n for n, p in enumerate(chapter, start) if label in p["text"]]
        figure["pages"] = [start + n - 1 for n in figure["leaves"]]
        require(hits == figure["pages"], f"Check pages of {label}: {hits}")
        for n in hits:
            require(figure["creator"] in pages[n-1]["text"] and
                    figure["source_url"] in [link.get("url") for link in pages[n-1]["links"]],
                    f"Missing credit for {label} on page {n}")

    dest = out / "review"
    dest.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=out) as tmp:
        work = Path(tmp)
        plates = work / "retrosoc-plates.pdf"
        article = work / "retrosoc-feature.pdf"
        args = [str(compiler()[0]), "compile", "--root", ".", "--font-path", "fonts",
                "--ignore-system-fonts", "--ignore-embedded-fonts", "--creation-timestamp",
                str(info["timestamp"]), str(source / "plates.typ"), str(plates)]
        run = subprocess.run(args, text=True, capture_output=True, encoding="utf8")
        require(not run.returncode and not run.stderr, run.stderr)
        full = PdfReader(plates, strict=True)
        require(len(full.pages) == len(spec["figures"]), "Unexpected plate count")
        vector_pages(full, 1, len(full.pages))
        require([p.title for p in full.outline] == [f["title"] for f in spec["figures"]],
                "Out-of-order figure companion")
        writer = PdfWriter()
        writer.append(original, pages=(start-1, start-1+count))
        writer.add_metadata({"/Title": row["title"], "/Subject": "Blit local editorial proof"})
        writer.write(str(article))
        excerpt = PdfReader(article, strict=True)
        require(len(excerpt.pages) == count and
                bookmarks(excerpt) == {title: n-start+1 for title, n in nav.items()},
                "Extracted pages or bookmarks changed")
        vector_pages(excerpt, 1, count, author_photo=avatar)
        proof = inspect_pdf(article)["pages"]
        for a, b in zip(chapter, proof):
            require(a["text"] == b["text"], "Article text changed during extraction")
            links = [dict(link, page=link["page"]-start+1) if "page" in link else link
                     for link in a["links"] if "page" not in link or start <= link["page"] < start + count]
            require(links == b["links"], "Extracted link or destination changed")

        # Keep the PDK reader independent of the first article in the group.
        lead = next(a for a in issue["articles"] if a.get("toc_group") == "projects")
        first_project = lead["page"] - lead.get("project_guide", {}).get("pages", 0)
        handouts = {}
        osoc = next((r for r in issue["articles"] if r["id"] == "osoc"), None)
        end = osoc["page"] + osoc["pages"] if osoc else start + count
        from classroom_review import excerpt as slice_story
        if osoc:
            local = work / "one-student-one-chip.pdf"
            slice_story(original, issue, osoc["page"], end - 1, osoc["title"], local)
            handouts[local.name] = digest(local)
        project_end = max(a["page"] + a["pages"] for a in issue["articles"] if a.get("toc_group") == "projects")
        external = [a for a in issue["articles"] if a.get("project_group") == "external"]
        if external:
            local = work / "open-silicon-world-tour.pdf"
            tour_start = external[0]["page"] - external[0].get("tour_guide", {}).get("pages", 0)
            slice_story(original, issue, tour_start, project_end - 1, "Open Silicon World Tour", local)
            handouts[local.name] = digest(local)
            for story in external:
                station = work / (story["id"] + ".pdf")
                slice_story(original, issue, story["page"], story["page"] + story["pages"] - 1,
                            story["title"], station)
                handouts[station.name] = digest(station)
        for name, stop, title in (("ics55-pdk.pdf", start, kit["title"]),
                                  ("project-spotlight.pdf", project_end, kit["section"])):
            first = kit["page"] if name == "ics55-pdk.pdf" else first_project
            path = work / name
            writer = PdfWriter()
            writer.append(original, pages=(first-1, stop-1))
            writer.add_metadata({"/Title": title, "/Subject": "Blit editorial proof"})
            writer.write(str(path))
            expected = {k: v-first+1 for k, v in bookmarks(original).items() if first <= v < stop}
            doc = PdfReader(path, strict=True)
            require(len(doc.pages) == stop-first and bookmarks(doc) == expected,
                    f"Check Project Spotlight excerpt {name}")
            check_pdk(doc, issue, by_id, start=kit["page"] - first + 1)
            if stop > start:
                vector_pages(doc, start - first + 1, count, author_photo=avatar)
            handouts[name] = digest(path)

        def reading_text(text):
            # New pages put the credit beside the figure, before the body.
            if "MONTHLY" in text:
                return text.split("MONTHLY", 1)[1].split(spec["credit"], 1)[0]
            body = re.sub(r"^(?:PROJECT SPOTLIGHT[^\n]*\n\d+ Blit|Blit ·[^\n]+)\n", "", text)
            return body.replace(spec["credit"], "")

        words = sum(len(re.findall(r"[A-Za-z0-9]+(?:[’-][A-Za-z]+)*", reading_text(p["text"])))
                    for p in chapter)
        result = dict(scope="public-proof", issue=info["issue"], revision=info["revision"],
                      dirty=info["dirty"], issue_pages=info["pages"], start=start, length=count,
                      pages_png=len(list((out / "pages").glob("*.png"))),
                      facing_pairs=len(list((out / "spreads").glob("*.png"))),
                      core_files=len(info["outputs"])+1, warnings=warnings,
                      contents=toc_targets(pages), bookmarks=nav, figures=len(full.pages),
                      approximate_words_including_headings_and_commands=words,
                      pdf_sha256=info["pdf_sha256"], article_sha256=digest(article),
                      project_excerpts=handouts,
                      plates_sha256=digest(plates), upstream=spec["commit"],
                      raster_images_in_article=int(avatar is not None), raster_technical_figures=0,
                      raster_images_in_companion=0,
                      upstream_simulations_run=False, magazine_released=False)
        require(digest(pdf) == info["pdf_sha256"], "Proof changed during review")
        for item in [article, plates, *(work / name for name in handouts)]:
            replace(item, dest / item.name)
        write_json(dest / "source-inventory.json", inventory)
        write_json(dest / "verification.json", result)
    return dict(message=f"Verified article and {len(full.pages)} source plates in {dest}", **result)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--out-dir", type=Path)
    cli(p, make_review)
