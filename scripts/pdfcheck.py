# SPDX-License-Identifier: MIT
"""Read the actual PDF. The same observations feed verification and comparison."""
from datetime import date
from itertools import combinations
from pathlib import Path
import re
from urllib.parse import urlsplit
from common import read_json
from structure import english, require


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


def embedded(page):
    names = []
    resources = page["/Resources"]
    if "/Font" not in resources:
        return []
    for ref in resources["/Font"].values():
        font = ref.get_object()
        name = str(font["/BaseFont"]).split("+")[-1].lstrip("/")
        face = font["/DescendantFonts"][0].get_object() if "/DescendantFonts" in font else font
        descriptor = face["/FontDescriptor"]
        require(any(k in descriptor for k in ("/FontFile", "/FontFile2", "/FontFile3")),
                f"Font is not embedded: {name}")
        names.append(name)
    return sorted(set(names))


def inspect_pdf(path):
    import pypdf
    try:
        reader = pypdf.PdfReader(path, strict=True)
        pages = []
        for i, page in enumerate(reader.pages, start=1):
            w, h = float(page.mediabox.width), float(page.mediabox.height)
            links = []
            for annotation in page.get("/Annots", []):
                a = annotation.get_object()
                require(a["/Subtype"] == "/Link", f"Unexpected annotation on page {i}")
                rect = list(map(float, a["/Rect"]))
                require(len(rect) == 4 and 0 <= rect[0] < rect[2] <= w + 0.1
                        and 0 <= rect[1] < rect[3] <= h + 0.1, f"Link outside page {i}")
                if "/Dest" in a:
                    dest = a["/Dest"]
                    target = reader.get_page_number(dest[0].get_object())
                    require(target is not None and 0 <= target < len(reader.pages),
                            f"Invalid link on page {i}")
                    link = dict(page=target + 1, position=list(map(str, dest[1:])))
                else:
                    action = a["/A"]
                    require(action["/S"] == "/URI", f"Unexpected PDF action on page {i}")
                    uri = str(action["/URI"])
                    url = urlsplit(uri)
                    require(url.scheme in ("http", "https") and url.hostname and not url.username,
                            f"Invalid URI on page {i}")
                    link = dict(url=uri)
                links.append(dict(rect=rect, **link))
            # Text origins are a useful warning. They cannot prove glyph bounds or clipping.
            outside = []

            def origin(text, cm, tm, font, size):
                x = tm[4] * cm[0] + tm[5] * cm[2] + cm[4]
                y = tm[4] * cm[1] + tm[5] * cm[3] + cm[5]
                if text.strip() and not (-0.1 <= x <= w + .1 and -.1 <= y <= h + .1):
                    outside.append((round(x, 2), round(y, 2)))

            text = page.extract_text(visitor_text=origin)
            pages.append(dict(size=[w, h], text=text, links=links, outside=outside,
                              fonts=embedded(page), rotation=page.rotation))
        def destinations(nodes):
            for node in nodes:
                if isinstance(node, list):
                    yield from destinations(node)
                else:
                    yield (node.title, reader.get_destination_page_number(node) + 1)
        return dict(title=reader.metadata.title, pages=pages, bookmarks=list(destinations(reader.outline)))
    except pypdf.errors.PyPdfError as error:
        raise ValueError(f"Unreadable PDF: {error}") from error


def compact(s):
    return "".join(s.lower().split())


# Issue 000 uses 8.6 pt IBM Plex Mono in an 87 mm block with 3.2 mm insets.
# A full extracted listing can still overflow the visible panel.
LISTING_MM = 87 - 2 * 3.2


def listing_widths(source, root=Path(".")):
    from PIL import ImageFont
    font = ImageFont.truetype(str(root / "fonts/ibmplexmono/IBMPlexMono-Regular.ttf"), 86)
    return [font.getlength(line.expandtabs()) * 25.4 / 720 for line in source.splitlines()]


def article_starts(issue, texts):
    """Find story titles after the cover and linked index, including displaced starts."""
    pages = [compact(text) for text in texts]
    # Opening posters quote the story title. A displaced story can start on
    # either side. Exclude a repeated short title in the right-hand footer.
    def running_start(row, page, number):
        if "opensiliconmonthly" in page:
            return True
        lines = [compact(line) for line in texts[number - 1].splitlines()]
        right = [line for line in lines if line.startswith("blit·") and line.endswith(f"{number:02}")]
        if right:
            body = "".join(line for line in lines if line not in right)
            return compact(row["title"]) in body
        return (any(line.startswith(compact(row["section"])) for line in lines[:2])
                and f"{number:02}blit" in lines)

    return [min((n for n, page in enumerate(pages[3:], 4) if compact(row["title"]) in page
                 and (("opener" not in row and row.get("toc_group") != "classroom")
                      or running_start(row, page, n))),
                key=lambda n: abs(n-row["page"]), default=None) for row in issue["articles"][2:]]


def start_errors(issue, texts):
    starts = article_starts(issue, texts)
    return [f"{row['id']}: expected page {row['page']}, "
            + (f"found page {actual}" if actual else "title not found after contents")
            for row, actual in zip(issue["articles"][2:], starts) if row["page"] != actual]


def toc_targets(pages):
    return [link["page"] for p in pages[1:3] for link in p["links"] if "page" in link]


def single_entry_index(issue):
    return issue["articles"][1].get("index_style") == "single-entry"


def planned_links(issue, actual=None):
    rows = [row for row in issue["articles"] if row["in_toc"]]
    plan = actual if actual is not None else {row["id"]: row["page"] for row in rows}
    result = [plan[issue["cover_story"]]]
    # Previous issues listed the cover twice and linked each R1 chapter.
    single = single_entry_index(issue)
    feature = next((r for r in rows if r["id"] == "retrosoc"), None)
    group = [r for r in rows if r.get("toc_group") == "projects" and r.get("project_group") != "external"]
    anchor = group[-1] if group else feature
    for item in rows:
        if single and item["id"] == issue["cover_story"]:
            continue
        if "tour_guide" in item:
            start = plan[item["id"]]
            result.append(start - item["tour_guide"]["pages"] if start is not None else None)
        if "project_guide" in item:
            start = plan[item["id"]]
            result.append(start - item["project_guide"]["pages"] if start is not None else None)
        result.append(plan[item["id"]])
        if not single and feature and item is anchor and plan[feature["id"]] is not None:
            result.extend(plan[feature["id"]] + c["offset"] for c in feature.get("chapters", []))
    return result


def expected_marks(issue):
    for row in issue["articles"][1:]:
        if "tour_guide" in row:
            tour = row["tour_guide"]
            for i, key in enumerate(("title", "map_title")):
                yield row["section"] + " / " + tour[key], row["page"] - tour["pages"] + i
        if "project_guide" in row:
            guide = row["project_guide"]
            for i, key in enumerate(("title", "map_title")):
                yield row["section"] + " / " + guide[key], row["page"] - guide["pages"] + i
        if "opener" in row:
            yield row["section"] + " / Section opener", row["page"] - row["opener"]["pages"]
        if "prelude" in row:
            yield row["section"] + " / " + row["prelude"]["title"], row["page"] - 1
        if "chapters" in row:
            for chapter in row["chapters"]:
                yield chapter["title"], row["page"] + chapter["offset"]
        else:
            yield row["section"] + " / " + row["title"], row["page"]


def check_navigation(issue, pages):
    errors = start_errors(issue, [p["text"] for p in pages])
    require(not errors, "Article starts: " + ", ".join(errors))
    rows = issue["articles"]
    for row in rows:
        if "opener" not in row:
            continue
        n = row["page"]
        left, right = pages[n - 3:n - 1]
        headline = compact(left["text"])
        group = [story for story in rows if story["template"] == row["template"]]
        links = [item["page"] for item in left["links"] if "page" in item]
        for story in group:
            start = story["page"]
            require(headline.count(compact(story["title"])) == 1 and
                    re.search(rf"(?<![0-9]){start:02}(?![0-9])", left["text"]) and links.count(start) >= 2,
                    f"Opener should link to page {start} via the number and title of {story['id']}")
        require(set(links) == {a["page"] for a in group}, "Check poster destinations")
        require(headline.endswith(f"{n-2:02}") and compact(right["text"]).endswith(f"{n-1:02}"),
                f"Wrong opener folios before page {n}")
        require(compact(row["opener"]["note"]) in compact(right["text"]),
                f"Incomplete editor's note before page {n}")
    targets = toc_targets(pages)
    require(targets == planned_links(issue), f"Wrong contents destinations: {targets}")
    index = "\n".join(p["text"] for p in pages[1:3])
    for row in rows:
        if not row["in_toc"]:
            continue
        number = f"{row['page']:02}"
        group = row.get("toc_group")
        if single_entry_index(issue) and row["id"] == issue["cover_story"]:
            banner = compact(row["section"] + number + row["title"])
            require(banner in compact(pages[1]["text"]) and compact(index).count(compact(row["title"])) == 1,
                    "Check the single linked cover banner")
            continue
        if row["id"] == "ecos-milestones":
            first = next(r for r in rows if r["id"] == "ecos-team")
            span = f'{first["page"]:02}–{row["page"] + row["pages"] - 1:02}'
            require(span in index and compact(index).count("milestones/" + number) == 1,
                    "Check the founders range and milestone shortcut")
            continue
        if row.get("project_group") == "external":
            require(number + compact(row.get("short", row["title"])) + compact(row["city"]) in compact(pages[2]["text"]),
                    f"Check the text index for {row['id']}")
            continue
        if group:
            header = row["section"]
            if group == "projects" and row.get("project_group") == "ecos":
                first = next(r for r in rows if "project_guide" in r)
                guide = first["project_guide"]
                header += guide["title"] + "/" + str(first["page"] - guide["pages"])
            require(sum(compact(line) == compact(header) for line in index.splitlines()) == 1,
                    f"Expected a single heading for the {group} group")
        label = compact(row["title"] if group in ("projects", "classroom") else row["section"] + row["title"])
        require(any(compact(s).startswith(number + label) for s in re.split(r"(?m)(?=^\d)", index)),
                f"Contents label for {row['id']} should be {number}")
    series = next((r for r in rows if r["id"] == "physical-design"), None)
    if series:
        first = series["page"]
        intro, guide, east, west = pages[first-1:first+3]
        targets = lambda page: [link["page"] for link in page["links"] if "page" in link]
        require("byyuchimiao" in compact(intro["text"]) and "ai" in compact(intro["text"]) and
                sorted(targets(guide)) == [first+2] * 3 + [first+3] * 2 and
                targets(east) == [first+1] * 3 and sorted(targets(west)) == [first+1, first+1, first+4],
                "Check preview byline, city stops, map returns and the next lesson")
    for lesson in rows:
        if "prelude" not in lesson:
            continue
        folio = lesson["page"] - 1
        page = pages[folio-1]
        trace = read_json(Path("issues") / issue["id"] / "assets/classroom/search.json")
        marked = compact(page["text"])
        require(trace["cost"] == len(trace["path"])-1 == 17 and len(trace["steps"]) == 46
                and compact(lesson["prelude"]["note"]) in marked
                and all(fragment in marked for fragment in ("start", "goal", "17steps/a*", "46visits"))
                and marked.endswith(str(folio)) and [x["page"] for x in page["links"] if "page" in x] == [folio+1],
                "Check the restored A* plate, trace, folio and lesson link")
    lab = next(r for r in rows if "example" in r)
    target = lab["page"] + lab["trace_offset"]
    directory = next((r for r in rows if r["id"] == "credits"), None)
    pos = directory["page"] - 1 if directory else -1
    reference = re.search(r"\bpage\s+(\d+)\b", pages[pos]["text"], re.I)
    require(reference and reference[1] == str(target), f"Closing lab reference should point to page {target}")
    chart = compact(pages[target - 1]["text"])
    require("edgerstcountled" in re.sub(r"[0-9]", "", chart),
            f"Missing timing chart on page {target}")


def check_timeline(story, data, pages, assets):
    """Check the printed index, destinations and visible credits against the dated posts."""
    start = story["page"]
    events = data["events"]
    timeline = pages[start - 1]
    text = compact(timeline["text"])
    links = timeline["links"]
    targets = [s["page"] for s in links if "page" in s]
    require(targets == list(range(start + 1, start + story["pages"])), "Check timeline links")
    for a, b in combinations([s["rect"] for s in links], 2):
        require(min(a[2], b[2]) <= max(a[0], b[0]) or min(a[3], b[3]) <= max(a[1], b[1]),
                "Overlapping timeline links")
    urls = [s["url"] for s in links if "url" in s]
    for event in events:
        number = start + event["offset"]
        page = pages[number - 1]
        words = compact(page["text"])
        site = [s["url"] for s in page["links"] if "url" in s]
        day = date.fromisoformat(event["date"])
        month = "JAN FEB MAR APR MAY JUN JUL AUG SEP OCT NOV DEC".split()[day.month - 1]
        posted = f"{day.day:02} {month} {day.year}"
        require(compact(posted + event["short"] + str(number)) in text,
                f"Check printed timeline entry {number}")
        require(all(compact(value) in words for value in (
            posted, event["title"], event["author"], "Back to the timeline",
            f'{event["offset"]:02}/{len(events)}'
        )) and event["source"] in site, f"Check milestone story {number}")
        require([s["page"] for s in page["links"] if "page" in s] == [start],
                f"Check timeline return on page {number}")
        if event["kind"] == "preview":
            require("PREVIEW" in page["text"], "Label the Maker Faire preview")
        if event["video"]:
            require(event["video"] in site and "blitteachingsketch" in words, "Missing lesson credit")
        for key in event["images"]:
            asset = assets[key]
            require(asset["source_url"] in site and compact(asset["credit_text"]) in words,
                    f"Check image credit for {key}")
            if key == event["sticker"]:
                require(urls.count(event["source"]) == 2 and asset["source_url"] in urls
                        and compact(asset["credit_text"]) in text, f"Check sticker credit for {key}")


def check_course(story, course, pages, illustration):
    """Check live map coordinates, editorial copy and return paths in the rendered PDF."""
    start = story["page"]
    cover, tour, left, right = pages[start-1:start+3]
    require(compact(course["subtitle"]) in compact(cover["text"]) and
            compact(illustration["credit_text"]) in compact(cover["text"]), "Check the title leaf")
    require(all(compact(p) in compact(tour["text"]) for p in [*course["intro"], course["aside"]]),
            "Missing text in the miniature city introduction")
    guide = sorted((a for a in tour["links"] if "page" in a), key=lambda a: a["rect"][0])
    require(len(guide) == len(course["stops"]) == 5, "All five landmarks must be clickable")
    for stop, link in zip(course["stops"], guide):
        body = pages[start+stop["leaf"]-1]
        region = compact(body["text"])
        # Typst includes a short lead-in above the target point in a PDF XYZ destination.
        top = (body["size"][1] - float(link["position"][2])) * 25.4 / 72
        require(stop["landmark"] in tour["text"] and link["page"] == start+stop["leaf"]
                and 0 <= stop["y"]+18-top <= 8 and
                all(compact(field) in region for field in
                    (stop["title"], stop["question"], stop["copy"], *stop["route"])),
                "Map target or article mismatch for " + stop["landmark"])
    for p in (left, right):
        for link in p["links"]:
            if link.get("page") == start + 1:
                top = (tour["size"][1] - float(link["position"][2])) * 25.4 / 72
                require(135 <= top <= 144, "Return link must reveal the map heading")
    require(all(compact(field) in compact(right["text"]) for field in [*course["loop"], *course["references"]]),
            "Check the reference desk and learning cycle")


def check_bylines(issue, pages, people, assets):
    """Read actual author text and source links from the assigned opening leaf."""
    for editor in people["editors"]:
        for key, bio in editor.get("bylines", {}).items():
            row = next(article for article in issue["articles"] if article["id"] == key)
            # The disposable reflow exercise substitutes a synthetic cover story.
            if issue.get("status") == "rehearsal" and key == issue["cover_story"]:
                continue
            start = row["page"] + row.get("byline_offset", 0)
            page = pages[start - 1]
            matches = [n for n in range(row["page"], row["page"] + row["pages"])
                       if compact(bio["text"]) in compact(pages[n - 1]["text"])]
            require(matches == [start], f"Misplaced or repeated bio for {key}")
            text = compact(page["text"])
            require(row["author"] == editor["id"] and editor["name"].upper() in page["text"]
                    and all(compact(value) in text for value in (editor["role"], editor["organization"], bio["text"])),
                    f"Missing or incorrect author introduction on page {start}")
            if editor["avatar_type"] == "initials":
                require(editor["initials"] in page["text"].split(), f"Missing initials on page {start}")
            elif editor["avatar_type"] == "github":
                asset = assets[editor["avatar"]]
                urls = [link.get("url") for link in page["links"]]
                require(asset["credit_text"] in page["text"] and urls.count(asset["source_url"]) == 3,
                        f"Check the portrait, name and GitHub credit on page {start}")


def check_cover(issue, page):
    cover = issue["articles"][0]
    # Archived issues predate explicit teaser records and include the R1 link.
    ids = cover.get("teasers", [issue["cover_story"], "retrosoc", "community"])
    starts = {a["id"]: a["page"] for a in issue["articles"]}
    targets = {a["page"] for a in page["links"] if "page" in a}
    require(targets == {starts[key] for key in ids}, f"Check cover destinations {targets}")
    if "layout_caption" in cover:
        lines = [" ".join(line.split()) for line in page["text"].splitlines()]
        require("© ECOS / " + cover["layout_caption"] in lines, "Check single-line ECOS credit")
        require("retrosoc" not in compact(page["text"]) and "full layout" not in page["text"].lower(),
                "Remove the old cover copy")
        require(f'{issue["expected_pages"]} PAGES' in lines, "Check the cover page count")


def check_project_guide(rows, pages, assets):
    """The map is a spread in its own right, with six round trips and no extra story."""
    entry = rows["ecc"]
    guide = entry["project_guide"]
    lead = entry["page"] - guide["pages"]
    atlas = lead + 1
    poster, diagram = pages[lead - 1:atlas]
    def targets(page):
        return [l["page"] for l in page["links"] if "page" in l]
    def urls(page):
        return {l.get("url") for l in page["links"]}
    require(lead in targets(pages[lead - 2]) and targets(poster) == [atlas]
            and compact(guide["title"]) in compact(poster["text"])
            and compact(guide["map_title"]) in compact(diagram["text"]),
            "Check the previous story, poster and ecosystem map")
    art = {a["id"]: a for a in assets}
    mark, image = (art[k] for k in guide["art"])
    require(mark["source_url"] in urls(pages[1])
            and {mark["source_url"], image["source_url"], image["reference_url"]} <= urls(poster)
            and "ecosteam" in compact(poster["text"]) and "ecost1" in compact(poster["text"]),
            "Missing ECOS credit or source")
    group = [r for r in rows.values() if r.get("project_group") == "ecos"]
    require(len(group) == 6, "The ECOS map needs six project nodes")
    for row in group:
        n = row["page"]
        home = pages[n - 1]
        require(n in targets(diagram) and atlas in targets(home)
                and f"ecosmap/{atlas}" in compact(home["text"])
                and f"p.{n}→" in compact(diagram["text"]), f"Check map round trip to {n}")


def check_ecc_pages(issue, rows, pages):
    story = rows["ecc"]
    start = story["page"]
    leaves = pages[start-1:start-1+story["pages"]]
    art = read_json(Path("issues") / issue["id"] / "credits.json")["assets"]
    if "project_guide" in story:
        check_project_guide(rows, pages, art)
    require(any(a.get("page") == start for a in pages[start-2]["links"]), "Check the handoff to ECC")
    for j, page in enumerate(leaves):
        targets = {a.get("page") for a in page["links"]}
        require(start + (6 if j < 6 else 0) in targets, "Check the ECC part links")
        if j in (0, 6):
            require("bybliteditorialteam" in compact(page["text"]), "Check both ECC bylines")
        if j == 5:
            require(rows["ecos-team"]["page"] in targets, "Check the E07 shuttle link")
        if j == 11:
            require(rows.get("studio", rows["ics55"])["page"] in targets, "Check the article after ECC")
    for a in art:
        if "ecc" not in a["used_in"]:
            continue
        shuttle = a["id"] == "team-shuttle"
        page = leaves[5 if shuttle else a["offset"]]
        urls = {x.get("url") for x in page["links"]}
        require(a["source_url"] in urls and (shuttle or a["download_url"] in urls)
                and ("ECOS Team" if shuttle else "Blit") in page["text"],
                f"Missing ECC figure credit for {a['id']}")


def check_studio(issue, rows, pages):
    start = rows["studio"]["page"]
    leaves = pages[start - 1:start - 1 + rows["studio"]["pages"]]
    targets = [{link.get("page") for link in page["links"]} for page in leaves]
    require("bybliteditorialteam" in compact(leaves[0]["text"])
            and {start + n for n in range(1, 5)} <= targets[0], "Check Studio byline and index")
    require(rows.get("factory", rows["ics55"])["page"] in targets[-1], "Check handoff from Studio")
    require(all(start in links for links in targets[1:]), "Check Studio return links")
    require(sum(link.get("page") == start for link in pages[1]["links"]) == 1,
            "Check Studio contents")
    assets = read_json(Path("issues") / issue["id"] / "credits.json")["assets"]
    for photo in assets:
        if "studio" not in photo["used_in"]:
            continue
        page = leaves[photo["offset"]]
        links = {link.get("url") for link in page["links"]}
        require(photo["credit_text"] in page["text"]
                and {photo["source_url"], photo["reference_url"]} <= links,
                f"Check Studio attribution for {photo['id']}")
        if photo["capture_kind"] == "video":
            require(photo["time"] in page["text"], "Check Studio replay timestamps")


def check_factory(issue, rows, pages):
    """Trace the two handoffs and verify both sources on each screen or photograph."""
    start = rows["factory"]["page"]
    leaves = pages[start - 1:start - 1 + rows["factory"]["pages"]]
    targets = [{link.get("page") for link in page["links"]} for page in leaves]
    require("bybliteditorialteam" in compact(leaves[0]["text"])
            and sum(link.get("page") == start for link in pages[1]["links"]) == 1,
            "Check Factory byline and contents")
    require(len(leaves) == 10 and {start - 1, start + 1, start + 2, start + 6, start + 8} <= targets[0]
            and all(start in t for t in targets[1:]) and rows["ics55"]["page"] in targets[-1]
            and all(start + i + 1 in targets[i] for i in range(1, 8)), "Check all ten Factory leaves")
    directory = Path("issues") / issue["id"]
    spec = read_json(directory / "factory.json")
    for row in spec["shuttles"]:
        fields = [row["code"], row["state"], row["deadline"], " / ".join(row["templates"])]
        require(compact(" ".join(fields)) in compact(leaves[1]["text"]), f"Check board for {row['code']}")
    registered = [a for a in read_json(directory / "credits.json")["assets"] if "factory" in a["used_in"]]
    for art in registered:
        page = leaves[art["offset"]]
        links = {a.get("url") for a in page["links"]}
        require(art["credit_text"] in page["text"] and {art["reference_url"], art["source_url"]} <= links,
                f"Missing Factory attribution for {art['id']}")
    for n, chip in enumerate(spec["memory"], 4):
        words = compact(leaves[n]["text"])
        require(all(compact(t) in words for t in [chip["instance"], "4 KiB", spec["corner"],
                    f"{chip['area']:,}", str(chip["access_ps"]/1000), "A[9:0]", "Q[31:0]"]),
                "Check the displayed macro, address bus, area and access time")
    require("GWEB" in leaves[4]["text"] and ".romcode" in leaves[5]["text"],
            "Check write control and ROM content guidance")


def check_osoc_pages(issue, row, pages):
    start = row["page"]
    leaves = pages[start - 1:start - 1 + row["pages"]]
    folder = Path("issues") / issue["id"]
    course = read_json(folder / "osoc.json")
    refs = {s["id"]: s["url"] for s in issue["sources"]}
    require("bybliteditorialteam" in compact(leaves[0]["text"])
            and course["version"] in compact(leaves[2]["text"])
            and "yuhengyang" in compact(leaves[4]["text"])
            and "olzhas" in compact(leaves[5]["text"]),
            "Check the OSOC byline, course version and profiles")
    for j, stop in enumerate(course["stages"]):
        page = leaves[2 if j < 3 else 3]
        require(all(compact(stop[key]) in compact(page["text"]) for key in ("title", "body", "check", "link"))
                and refs["osoc-" + stop["entry"]] in {a.get("url") for a in page["links"]},
                f"Incomplete OSOC stage {stop['stage']}")
    for asset in read_json(folder / "credits.json")["assets"]:
        if row["id"] in asset["used_in"]:
            page = leaves[asset["offset"]]
            urls = {a.get("url") for a in page["links"]}
            require({asset["reference_url"], asset["source_url"]} <= urls
                    and compact(asset["credit_text"]) in compact(page["text"]),
                    f"Missing OSOC credit for {asset['id']}")
    require(sum(a.get("page") == start for a in pages[1]["links"]) == 1,
            "The OSOC entry should open from the project group")


def check_tour(issue, pages):
    directory = Path("issues") / issue["id"]
    photos = {a["id"].removeprefix("tour-"): a for a in read_json(directory / "credits.json")["assets"]
              if a["id"].startswith("tour-")}
    tour = [a for a in issue["articles"] if a.get("project_group") == "external"]
    starts = [r["page"] for r in tour]

    def destinations(n):
        return [t["page"] for t in pages[n-1]["links"] if "page" in t]

    def urls(n):
        return {t.get("url") for t in pages[n-1]["links"]}

    def credited(n, key):
        asset = photos[key]
        require(asset["source_url"] in urls(n) and compact(asset["credit_text"]) in compact(pages[n-1]["text"]),
                f"Check photograph {key} and visible credit on {n}")

    index = starts
    if "tour_guide" in tour[0]:
        guide = tour[0]["tour_guide"]
        entry = starts[0] - guide["pages"]
        index = [entry, *starts]
        require(destinations(entry) == [entry+1] and destinations(entry+1) == [*starts, starts[-1], starts[0], starts[0]]
                and entry in destinations(len(pages)-1)
                and all(guide["data_url"] in urls(n) and "Natural Earth" in pages[n-1]["text"]
                        for n in (entry, entry+1)), "Check the World Tour map and credits")
        chart = pages[entry]
        hotspots = [a for a in chart["links"] if "page" in a][:len(tour)]
        scale = 25.4 / 72
        for city, hotspot in zip(tour, hotspots, strict=True):
            lon, lat = city["route_point"]
            px = (78 + ((lon - 23) % 360)*1524/360)/10
            py = chart["size"][1]*scale - (72 + (97 - lat)*.533)
            left, bottom, right, top = (v*scale for v in hotspot["rect"])
            require(left < px < right and bottom < py < top, "Missing map pin for " + city["city"])
        for a, b in combinations(hotspots, 2):
            x, y, r, t = a["rect"]
            xx, yy, rr, tt = b["rect"]
            require(r <= xx or rr <= x or t <= yy or tt <= y, "World Tour map targets overlap")
        require(compact(guide["title"]) in compact(pages[entry-1]["text"])
                and "whogetstomakeachip?" in compact(chart["text"])
                and compact(chart["text"]).endswith(f"{starts[0]}→mapdata·naturalearth{entry+1}"),
                "Check the World Tour opening title, first stop and map folio")
    require(destinations(3)[:len(index)] == index and index[0] in destinations(index[0] - 1)
            and not any("url" in link for link in pages[2]["links"]), "Check the text-only World Tour index")
    for stop in tour:
        n = stop["page"]
        story = read_json(directory / "articles/tour" / (stop["id"] + ".json"))
        if "poster_crop" in photos[stop["photo"]]:
            display = compact(pages[n-1]["text"])
            require(sorted(destinations(n)) == [3, n + 1, n + 1]
                    and all(compact(word) in display for word in
                            [f"{tour.index(stop)+1:02}", "World Tour", stop["city"], stop["title"]])
                    and "worldtourbybliteditorialteam" in compact(pages[-2]["text"]),
                    f"Check poster, links and collective byline for stop {n}")
        else:
            require(set(destinations(n)) == set(starts + [3, n + 1])
                    and "bybliteditorialteam" in compact(pages[n-1]["text"]), f"Check stop {n}")
        for f, leaf in enumerate(story["pages"], n + 1):
            text = compact(pages[f-1]["text"])
            require(3 in destinations(f) and (f < n + 7 or n + 8 in destinations(f))
                    and all(r["url"] in urls(f) for r in leaf["refs"]), f"Check tour links on {f}")
            for fragment in [leaf["title"], leaf["intro"], leaf.get("aside", ""), *(a["text"] for a in leaf["blocks"]),
                             *(a["caption"] for a in leaf["images"])]:
                require(compact(fragment) in text, f"Incomplete tour text on {f}: {fragment[:36]}")
            for art in leaf["images"]:
                credited(f, art["key"])
        city = photos[stop["photo"]]
        label = {"CC0-1.0": "CC0", "CC-BY-3.0": "CC BY 3.0", "CC-BY-4.0": "CC BY 4.0",
                 "CC-BY-SA-4.0": "CC BY-SA 4.0"}.get(city["license"], city["license"])
        require(city["license_url"] in urls(n) and compact(label) in compact(pages[n - 1]["text"]),
                f"Missing city license or source on {n}")
        credited(n, stop["photo"])


def check_pdf(path, issue):
    doc = inspect_pdf(path)
    pages = doc["pages"]
    require(len(pages) == issue["expected_pages"], "PDF page count mismatch")
    require(doc["title"] == issue["title"], "Wrong PDF title")
    warnings = []
    prototype_layout = issue["id"] == "000" or issue.get("status") == "rehearsal"
    if prototype_layout:
        check_navigation(issue, pages)
        if "editorial" in issue:
            expected = list(expected_marks(issue))
            require(doc["bookmarks"] == expected, f"Check PDF outline: {doc['bookmarks']}")
            check_cover(issue, pages[0])
            rows = {r["id"]: r for r in issue["articles"]}
            if "ecc" in rows:
                check_ecc_pages(issue, rows, pages)
            if "studio" in rows:
                check_studio(issue, rows, pages)
            if "factory" in rows:
                check_factory(issue, rows, pages)
            if "osoc" in rows:
                check_osoc_pages(issue, rows["osoc"], pages)
            if "pulp" in rows:
                check_tour(issue, pages)
            if "physical-design" in rows:
                series = rows["physical-design"]
                directory = Path("issues") / issue["id"]
                city = next(a for a in read_json(directory / "credits.json")["assets"]
                            if a["id"] == series["hero_art"])
                check_course(series, read_json(directory / "course-outline.json"), pages, city)
                credit = compact(city["creator"] + " illustrated the miniature city with AI")
                require(credit in compact(pages[rows["credits"]["page"] - 1]["text"]),
                        "Check the city illustration credit in the masthead")
                for key in city["used_in"]:
                    urls = [link.get("url") for link in pages[rows[key]["page"] - 1]["links"]]
                    require(city["source_url"] in urls, "Missing link to the city artwork")
            if "people" in rows or "ecos-milestones" in rows:
                folder = Path("issues") / issue["id"]
                art = {a["id"]: a for a in read_json(folder / "credits.json")["assets"]}
                if "ecos-milestones" in rows:
                    check_timeline(rows["ecos-milestones"], read_json(folder / "milestones.json"), pages, art)
                if "people" in rows:
                    check_bylines(issue, pages, read_json(folder / "people.json"), art)
    for i, page in enumerate(pages, start=1):
        require(page["fonts"] and page["text"].strip() and "\ufffd" not in page["text"],
                f"Missing text or fonts on page {i}")
        if prototype_layout:
            require(all(abs(x * 25.4 / 72 - y) < 0.05 for x, y in zip(page["size"], (168, 252)))
                    and page["rotation"] == 0, f"Wrong page geometry on page {i}")
        if issue["language"] == "en":
            english(page["text"], f"PDF page {i}")
        if page["outside"]:
            warnings.append(f"Text origin outside page {i}. Inspect the PDF.")
        if any(p["text"] == page["text"] for p in pages[:i - 1]):
            warnings.append(f"Repeated text on page {i}")
    for entry in issue["articles"]:
        start = entry["page"]
        text = compact(pages[start - 1]["text"])
        require(compact(entry["title"]) in text, f"Missing title on page {start}")
        if "example" in entry:
            rtl = Path(entry["example"]["rtl"]).read_text(encoding="utf-8")
            listing = start + entry.get("listing_offset", 0)
            require(compact(rtl) in compact(pages[listing-1]["text"]), f"Incomplete RTL listing on page {listing}")
            if prototype_layout:
                for line, width in enumerate(listing_widths(rtl), start=1):
                    if width > LISTING_MM:
                        warnings.append(f"Check RTL line {line} on page {listing}: "
                                        f"estimated {width:.1f} mm for a {LISTING_MM:.1f} mm panel")
    urls = {link["url"] for p in pages for link in p["links"] if "url" in link}
    expected = {s["url"] for s in issue["sources"]} | {issue["repository"]}
    require(expected <= urls, f"Missing PDF links: {sorted(expected - urls)}")
    if prototype_layout:
        require("https://creativecommons.org/licenses/by/4.0/" in urls, "Missing license link")
    return doc, warnings
