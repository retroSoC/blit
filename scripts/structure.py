# SPDX-License-Identifier: MIT
"""Validate the v1 issue records and reconcile them with Typst's actual inputs."""
from datetime import date
from pathlib import Path
import re
from urllib.parse import urlsplit

from common import check_issue, confined, digest, read_json
from asset_records import check_download, kind, matches_pin, photo_windows, require


def index(entries, kind):
    keys = [item["id"] for item in entries]
    require(all(isinstance(k, str) and k.strip() for k in keys)
            and len(set(keys)) == len(keys), f"Empty or duplicate {kind} ID")
    return set(keys)


def file(path, directory):
    checked = confined(path, directory)
    require(checked.is_file(), f"Missing input: {checked}")
    return checked.as_posix()


def check_plan(issue, *, before_inserts=False, legacy_factory=False, legacy_tour=None):
    cursor = 1
    rows = issue["articles"]
    openers = set()
    shift = 0
    for index_in_issue, row in enumerate(rows):
        if "project_guide" in row:
            guide = row["project_guide"]
            require(row["id"] == "ecc" and row.get("project_group") == "ecos"
                    and cursor % 2 == 0 and not {"opener", "prelude"} & row.keys()
                    and guide["pages"] == 2 and guide["id"] == "ecos-projects"
                    and guide["file"] == "articles/ecos-projects.typ" and guide["title"] and guide["map_title"]
                    and guide["art"] == ["team-mark", "factory-t1"], "Check the two ECOS guide pages")
            cursor += guide["pages"]
        if "tour_guide" in row:
            route = row["tour_guide"]
            require(row["id"] == "pulp" and isinstance(route, dict) and route.get("pages") == 2
                    and cursor % 2 == 0 and route.get("title") and route.get("map_title")
                    and route.get("data_url", "").startswith("https://www.naturalearthdata.com/")
                    and route["file"] == "articles/tour/frontispiece.typ"
                    and route["art"] == ["orbit-plate", "orbit-map"], "Check the World Tour spread")
            cursor += route["pages"]
        if "prelude" in row:
            plate = row["prelude"]
            require(not shift and row["id"] == "classroom" and row["template"] == "classroom" and
                    index_in_issue > 0 and rows[index_in_issue - 1]["id"] == "physical-design"
                    and "opener" not in row and cursor % 2 == 0
                    and isinstance(plate, dict) and type(plate.get("pages")) is int and plate["pages"] == 1
                    and plate.get("file") == "articles/openers/astar-plate.typ"
                    and plate.get("art") == ["search"] and plate.get("title") == "A* route map"
                    and 30 <= len(plate.get("note", "").split()) <= 50,
                    "Expected a single A* route map immediately before the lesson")
            cursor += plate["pages"]
            shift = plate["pages"]
        if "opener" in row:
            pair = row["opener"]
            require(isinstance(pair, dict) and pair.get("pages") == 2 and (cursor - shift) % 2 == 0
                    and isinstance(pair.get("note"), str) and 30 <= len(pair["note"].split()) <= 50
                    and isinstance(pair.get("file"), str) and pair["file"].endswith(".typ")
                    and pair["file"] not in openers and isinstance(pair.get("art"), list)
                    and pair["art"] and all(isinstance(k, str) for k in pair["art"]),
                    f"Check opener for {row['id']}")
            openers.add(pair["file"])
            cursor += pair["pages"]
        require(type(row["pages"]) is int and row["pages"] > 0 and row["page"] == cursor,
                f"Invalid allocation for {row['id']}, expected start {cursor}")
        require(isinstance(row["topics"], list) and row["topics"] and
                all(isinstance(t, str) and t.strip() for t in row["topics"]), "Missing topic")
        require(type(row["in_toc"]) is bool, "Invalid contents flag")
        if row["template"] == "brand-insert":
            require(not row["in_toc"] and (cursor - shift) % 2 == 0 and row["pages"] % 2 == 0,
                    f"Expected an unlisted brand spread: {row['id']}")
        elif row["in_toc"]:
            require((cursor - shift) % 2 == 0 and row["pages"] % 2 == 0, f"Unpaired spread: {row['id']}")
        if "break_after" in row:
            require(type(row["break_after"]) is int and 0 < row["break_after"] < len(row["title"].split()),
                    f"Invalid title split for {row['id']}")
        if "example" in row:
            for key in ("listing_offset", "trace_offset"):
                require(type(row[key]) is int and 0 <= row[key] < row["pages"],
                        f"Invalid {key} for {row['id']}")
        cursor += row["pages"]
    require(cursor - 1 == issue["expected_pages"], "Article budgets do not fill the issue")
    require(rows[0]["template"] == "cover" and rows[0]["pages"] == 1 and
            rows[1]["template"] == "contents" and rows[1]["pages"] == 2 and
            rows[-1]["template"] == "back-cover" and rows[-1]["pages"] == 1,
            "Check both covers and the facing index")
    # Covers are singles. All body budgets exclude the optional lead-in leaf.
    for row in rows[1:-1]:
        require(row["pages"] % 2 == 0, f"Unpaired spread: {row['id']}")
    inserts = [r for r in rows if r["template"] == "brand-insert"]
    annual = next((r for r in rows if r["id"] == "annual-picks"), {})
    # Older guides predate the Espressif profile and explicit profile order.
    pair = ["spacemit", "xuantie"]
    order = annual.get("profiles", pair)
    require(order in (pair, pair + ["espressif"]) and
            [r["id"] for r in inserts] == ([] if before_inserts else order),
            "Check the processor profiles and their reading order")
    require(all(r["in_toc"] == (r["template"] not in
                {"cover", "contents", "brand-insert", "boards", "selector", "back-cover"}) for r in rows),
            "Check the index flags")
    extras = {"founding", "people", "founders", "milestones", "credits", "spotlight", "annual-picks"}
    if any(r["template"] in ("annual-picks", "boards", "selector") for r in rows):
        check_annual(rows, order)
    sections = [r for r in rows if r["in_toc"] and r["template"] not in extras]
    if "editorial" in issue:
        check_editorial(issue, legacy_factory=legacy_factory, legacy_tour=legacy_tour)
    kinds = {"briefs", "feature", "classroom", "tools", "deep-dive", "workshop", "hardware", "community"}
    require({r["template"] for r in sections} == kinds, "Expected the eight distinct Issue 000 sections")
    for kind in kinds:
        group = [a for a in sections if a["template"] == kind]
        first = group[0]
        require(rows[rows.index(first):rows.index(first)+len(group)] == group,
                "Keep a department's articles together")
        if len(group) > 1:
            require(all(a["section"] == first["section"] and a.get("toc_group") == kind for a in group),
                    "Use a common section name and contents group")
        if openers:
            require([a for a in group if "opener" in a] == [first],
                    "Only the first story may carry the department opener")
    if openers:
        require(len(openers) == len(kinds), "Provide one opener for every recurring department")
    feature = next(r for r in sections if r["template"] == "feature")
    require(feature["id"] == issue["cover_story"] and feature["title"] == rows[0]["title"],
            "Cover story and cover headline disagree")
    cover = rows[0]
    if "teasers" in cover or "layout_caption" in cover:
        require(cover.get("teasers") == [feature["id"], "community"]
                and isinstance(cover.get("layout_caption"), str) and cover["layout_caption"].strip(),
                "Check the cover caption and both story targets")


TOUR = {
    "pulp": "Zürich",
    "ihp": "Frankfurt (Oder)",
    "lowrisc": "Cambridge",
    "tiny-tapeout": "Valencia",
    "openhw": "Ottawa",
    "chipyard": "Berkeley",
    "openroad": "San Diego",
    "ac3e": "Valparaíso",
    "fossi": "Sydney",
    "ishi-kai": "Tokyo",
    "xiangshan": "Beijing",
    "wafer-space": "Singapore",
    "shakti": "Chennai",
    "auc": "Cairo",
}
SIX_STOPS = ("pulp", "openhw", "lowrisc", "tiny-tapeout", "wafer-space", "ishi-kai")
FOUR_STOPS = ("pulp", "tiny-tapeout", "wafer-space", "ishi-kai")
STAGES = ("draft", "edited", "technically-reviewed", "layout-reviewed", "approved", "frozen")


def check_annual(rows, order):
    """Keep the brand spreads, board directory and project selector together."""
    tail = rows[-(6 + len(order)):]
    require([a["id"] for a in tail] == [
        "community", "annual-picks", *order, "boards", "selector", "credits", "back"
    ], "Check the annual reading order")
    guide, boards, selector = tail[1], tail[-4], tail[-3]
    require(guide["pages"] == selector["pages"] == 2 and
            all(a["pages"] == 4 for a in tail[2:-4]), "Check annual allocations")
    require(all(a["id"] == a["template"] for a in (guide, boards, selector)), "Wrong special section")
    lineup = boards["chapters"]
    count = 10 if "espressif" in order else 9
    require(len(lineup) == len({b["key"] for b in lineup}) == count,
            "Expected distinct board recommendations")
    if "espressif" in order:
        kit = lineup[-1]
        require(kit["key"] == "mosaico" and kit["chip"] == "ESP32-S31" and kit["pages"] == 2,
                "Check the closing ESP-Mosaico spread")
    pos = 0
    for number, board in enumerate(lineup, 1):
        require(board["number"] == number and board["pages"] in (1, 2) and board["offset"] == pos
                and (board["pages"] == 1 or pos % 2 == 0), "Board crosses the wrong gutter")
        require(all(board.get(field) for field in (
            "brand", "chip", "photos", "community", "limit", "official", "result", "checked",
            "grade", "history", "project", "ram", "storage", "year"
        )), "Incomplete board evidence")
        pos += board["pages"]
    require(pos == boards["pages"], "Guide budget mismatch")


def check_founders(entry):
    """Retain the earlier spread when comparing against a historical proof."""
    if "collections" not in entry:
        require(entry["pages"] == 2 and "chapters" not in entry, "Missing founders wall")
        return
    groups = entry["collections"]
    require(entry["pages"] == 4 and [c["offset"] for c in entry["chapters"]] == [0, 2],
            "Expected the founders profile and chip wall on consecutive spreads")
    require([(g["prefix"], g["offset"], len(g["plates"])) for g in groups]
            == [("S", 2, 9), ("C", 3, 4), ("E", 3, 8)], "Invalid founders collections")
    names = [name for group in groups for name in group["plates"]]
    require(len(set(names)) == len(names), "Repeated founders plate")
    require(groups[2]["plates"][6] == "team-shuttle", "ECOS2507 belongs to the ECC collection")


def check_milestones(article, data, artwork):
    events = data["events"]
    require(article["title"] == data["title"] and article["deck"] == data["deck"]
            and len(events) + 1 == article["pages"] and data["rows"] == [2, 2, 3, 3, 3]
            and sum(data["rows"]) == len(events), "Check milestone page budget and timeline rows")
    dates = [date.fromisoformat(e["date"]) for e in events]
    require(dates == sorted(set(dates)) and dates[0].isoformat() == data["founding_date"] == "2025-09-01"
            and dates[-1] <= date.fromisoformat(data["archive_as_of"]), "Check milestone publication order")
    ids = [key for e in events for key in e["images"]]
    by_id = {a["id"]: a for a in artwork if article["id"] in a["used_in"]}
    require(set(ids) == set(by_id) and len(set(ids)) == len(ids) == 25
            and sum(bool(e["sticker"]) for e in events) == 6, "Check milestone photographs")
    for n, e in enumerate(events, 1):
        stamp = e["date"].replace("-", "")
        require(e["offset"] == n and all(e[k].strip() for k in ("title", "short", "author", "tag"))
                and re.fullmatch(f"https://openecos[.]com/en/news/{stamp}_[a-z0-9_]+/", e["source"])
                and (e["kind"] == "preview") == (n == len(events)), "Check milestone date, source and type")
        if e["video"]:
            require(not e["images"] and e["style"] == "lesson"
                    and e["video"] == f"https://openecos.com/en/res/img/web/news/{stamp}/01.mp4",
                    "Keep the original video link and teaching sketch together")
        else:
            require(1 <= len(e["images"]) <= 3 and e["style"] in ("lab", "field"),
                    "Check milestone story images")
        require(e["sticker"] is None or e["sticker"] in e["images"], "Unknown timeline sticker")
        for key in e["images"]:
            art = by_id[key]
            require(kind(art) == "release" and art["reference_url"] == e["source"]
                    and art["creator"] == art["credit_text"] and "credits" in art["used_in"]
                    and art["original_url"].startswith("https://openecos.com/en/res/img/")
                    and re.fullmatch("[a-f0-9]{64}", art["original_sha256"])
                    and min(art["pixel_width"], art["pixel_height"]) > 0,
                    f"Check milestone provenance for {key}")


def check_ecc(data, assets):
    """Keep the GCD run separate from the real shuttle in the sidebar."""
    shots = {a["id"]: a for a in assets if "ecc" in a["used_in"]}
    offsets = {"run-gcd": 0, "run-placement": 3, "run-clocks": 4,
               "run-junction": 6, "run-first-metal": 11, "run-stack": 11}
    require(set(shots) == set(offsets) | {"team-shuttle"}, "Check the six ECC plots and E07")
    for key, offset in offsets.items():
        item = shots[key]
        require(kind(item) == "release" and item.get("offset") == offset
                and item["creator"] == "Blit Editorial Team" and item["license"] == "CC-BY-4.0"
                and item.get("pixel_width", 0) > 0 and item.get("pixel_height", 0) > 0,
                f"Check ECC publication record for {key}")
    require(len({shots[key]["sha256"] for key in offsets}) == 6, "Repeated ECC plot")
    steps = [step[2] for step in data["steps"]]
    require(len(steps) == len(set(steps)) == 21 and steps[0] == "synthesis"
            and steps[10:12] == ["routing", "filler"] and steps[-1] == "harden",
            "Use the completed 21-step GCD run")
    require(data["cell_count"] == sum(data["mix"].values()) == 295, "Check the mapped cell tally")
    samples = data["samples"]
    require([s["ns"] for s in samples] == list(range(25, 126, 10))
            and all(s[port + "_" + pin] in (0, 1)
                    for s in samples for port in ("req", "resp") for pin in ("val", "rdy"))
            and [s["ns"] for s in samples if s["req_val"] and s["req_rdy"]] == [35]
            and [s["ns"] for s in samples if s["resp_val"]] == [105, 115, 125]
            and [s["ns"] for s in samples if s["resp_val"] and s["resp_rdy"]] == [125],
            "Check both ECC transaction handshakes")


def check_studio_art(assets):
    """Check the source document, the published crop and the replay film strip."""
    offsets = {"bench": 0, "hub": 1, "wizard": 1, "actions": 2, "checks": 2,
               "timing": 3, "reports": 3, "viewer": 4, "kit": 5,
               "place": 5, "clock": 5, "route": 5}
    times = {"place": "02:01", "clock": "02:07", "route": "02:11"}
    art = [a for a in assets if "studio" in a["used_in"]]
    require(index(art, "Studio image") == {"studio-" + k for k in offsets},
            "Check the nine Studio screens and three video frames")
    for a in art:
        key = a["id"].removeprefix("studio-")
        size = a["dimensions"]
        require(kind(a) == "release" and "credits" in a["used_in"]
                and a["creator"] == a["credit_text"] == "ECOS Team"
                and a["offset"] == offsets[key] and a["capture_version"]
                and len(size) == 2 and all(type(n) is int and n > 0 for n in size)
                and 0 < a["print_mm"] <= size[0] * 25.4 / 300
                and re.fullmatch(r"https://github\.com/openecos-projects/ecos-studio/blob/"
                                 r"[0-9a-f]{40}/ecos/docs/.+", a["reference_url"]),
                f"Check Studio credit, source and scale for {key}")
        if key in times:
            require(a["capture_kind"] == "video" and a["time"] == times[key]
                    and size == a["source_px"] == [960, 544] and "crop_xywh" not in a
                    and "user-guide.md#" in a["reference_url"],
                    f"Keep the complete Studio replay frame at {times[key]}")
        else:
            x, y, w, h = a["crop_xywh"]
            require(a["capture_kind"] == "official" and a["reference_url"].endswith(".png")
                    and re.fullmatch("[a-f0-9]{64}", a["original_sha256"])
                    and re.fullmatch("[a-f0-9]{40}", a["git_blob"])
                    and all(type(n) is int for n in (x, y, w, h))
                    and [w, h] == size and min(x, y) >= 0
                    and x + w <= a["source_px"][0] and y + h <= a["source_px"][1]
                    and (key not in ("bench", "hub", "wizard", "actions") or y + h <= 930),
                    f"Check Studio source pixels for {key}")


def check_factory_art(schedule, assets, *, legacy_factory=False):
    """Keep the dated shuttle board distinct from the site's sample order."""
    board = schedule["shuttles"]
    require(schedule["schema_version"] == 1 and schedule["as_of"] == "2026-12-26"
            and [s["code"] for s in board] == ["ECOS55-2512", "ECOS55-2610", "ECOS55-2704"]
            and [s["templates"] for s in board] == [["MPW", "Frame", "OSOC"]] * 2 + [["MPW"]],
            "Check the Factory snapshot and the MPW-only listing")
    site = "https://factory.openecos.com/"
    report = "https://openecos.com/en/news/20260922_1st_55nm_tapeout_results/"
    shift = 0 if legacy_factory else 4
    views = {"departures": (1, site + "shuttles"), "catalog": (1, site + "ip"),
             "ring": (3 + shift, site + "templates"), "submission": (4 + shift, site),
             "order": (4 + shift, site), "production": (4 + shift, site),
             "t1": (5 + shift, report), "display": (5 + shift, report)}
    drawings = {}
    if legacy_factory:
        # Only the historical 197-page edition used Blit drawings on pages 60 and 62.
        drawings = {"wafer": (0, site), "dedicated": (2, site + "templates"), "shared": (2, site + "templates")}
        views.update(drawings, templates=(2, site + "templates"))
    else:
        groups = [(0, "", ["wafer", "shot", "mpc-die", "slot"]), (2, "ip", ["index", "uart"]),
                  (3, "ip", ["pll", "phy", "compiled"]), (4, "ip/sram", ["sram", "sram-pins"]),
                  (5, "ip/rom", ["rom", "rom-pins"]), (6, "templates", ["mpw-symbol", "mpc-symbol"])]
        views.update({"ip-" + k: (n, site + path) for n, path, keys in groups for k in keys})
    art = [a for a in assets if "factory" in a["used_in"]]
    require(index(art, "Factory art") == {"factory-" + key for key in views}, "Incomplete Factory artwork")
    for a in art:
        key = a["id"].removeprefix("factory-")
        require("credits" in a["used_in"] and (a["offset"], a["reference_url"]) == views[key],
                f"Check Factory placement and attribution for {key}")
        if key in drawings:
            require(kind(a) == "original" and a["creator"] == "Blit Editorial Team"
                    and a["license"] == "CC-BY-4.0" and a["path"].endswith(f"/factory/{key}.svg"),
                    f"Keep the original Factory diagram for {key}")
            continue
        require(kind(a) == "release" and a["path"].endswith(".png"), f"Check Factory export for {key}")
        w, h = a["dimensions"]
        require(a["creator"] == a["credit_text"] == "ECOS Team" and a["accessed"] == schedule["as_of"]
                and re.fullmatch("[0-9a-f]{64}", a["original_sha256"])
                and 0 < a["print_mm"] <= w * 25.4 / 300 and h > 0, f"Check Factory artwork {key}")
        if a["reference_url"] == report or key.endswith("-symbol"):
            require(a["source_px"] == [w, h] and "crop_xywh" not in a, "Keep original full figure")
        else:
            x, y, width, height = a["crop_xywh"]
            require(min(x, y) >= 0 and (width, height) == (w, h)
                    and x + w <= a["source_px"][0] and y + h <= a["source_px"][1], f"Check crop {key}")
    if legacy_factory:
        return
    require([v["count"] for v in schedule["categories"]] == [4, 2, 2, 18], "Check IP catalog snapshot")
    require(schedule["corner"] == "TT  /  1.20 V  /  25 °C", "Check common preview conditions")
    for row, key, mux, count in zip(schedule["memory"], ("SRAM", "ROM"), (4, 8), (14, 15), strict=True):
        require(row["name"] == key and (row["words"], row["bits"], row["mux"], row["files"]) == (1024, 32, mux, count)
                and row["instance"].startswith(f"ics55_ecos_{key.lower()}_1024x32_m{mux}_"),
                "Keep the two 4 KiB instances and their variants distinct")


def check_osoc(course, sources, assets):
    """Check stage order, source keys and the six photographs and marks in the spotlight."""
    stages = course["stages"]
    require(course["version"] == "v26.07" and [s["stage"] for s in stages] == list("FEDCBAS")
            and all("osoc-" + s["entry"] in sources for s in stages), "Check the v26.07 route")
    photos = [a for a in assets if "osoc" in a["used_in"]]
    offsets = {"osoc-zurich": 0, "osoc-mark": 0, "osoc-founders": 1,
               "osoc-class": 1, "osoc-beijing": 5, "osoc-board": 5}
    require({a["id"]: a["offset"] for a in photos} == offsets, "Check the OSOC inventory")
    for art in photos:
        require(kind(art) == "release" and "credits" in art["used_in"]
                and art["creator"] == art["credit_text"]
                and re.fullmatch(r"[0-9a-f]{64}", art["original_sha256"])
                and all(type(i) is int and i > 0 for i in art["dimensions"])
                and len(art["dimensions"]) == 2
                and all(urlsplit(art[key]).scheme == "https" and urlsplit(art[key]).netloc
                        in {"ysyx.oscc.cc", "openecos.com"} for key in ("original_url", "reference_url")),
                f"Check OSOC provenance for {art['id']}")


def check_editorial(issue, *, legacy_factory=False, legacy_tour=None):
    desk = issue["editorial"]
    require(desk["stage"] in STAGES, "Invalid desk stage")
    by_id = {a["id"]: a for a in issue["articles"]}
    for name, template in (("retrosoc", "spotlight"), ("founding", "founding"), ("credits", "credits")):
        require(by_id.get(name, {}).get("template") == template, f"Missing {name}")
    team = [r for r in issue["articles"] if r["template"] == "founders" or r["id"] == "ecos-team"]
    if team:
        entry = team[0]
        following = entry["page"] + entry["pages"]
        story = by_id.get("ecos-milestones")
        if story:
            require(story["template"] == "milestones" and story["author"] == "ecos-team"
                    and story["page"] == following and story["pages"] == 14
                    and entry["section"] == story["section"] == "Founders"
                    and entry.get("toc_group") == story.get("toc_group") == "founders",
                    "Keep the milestones together after the chip wall")
            following += story["pages"]
        letter = by_id["founding"]
        previous = by_id.get("people", letter)
        if previous is not letter:
            require(previous["template"] == "people" and previous["in_toc"]
                    and previous["pages"] == 2 and previous["page"] == letter["page"] + letter["pages"]
                    and previous["author"] == letter["author"]
                    and [chapter["offset"] for chapter in previous["chapters"]] == [0, 1],
                    "Keep both directory pages after the founding editorial")
        require(len(team) == 1 and entry["id"] == "ecos-team" and entry["template"] == "founders"
                and entry["author"] == "ecos-team"
                and entry["page"] == previous["page"] + previous["pages"]
                and by_id["briefs"]["page"] == following
                + by_id["briefs"].get("opener", {}).get("pages", 0),
                "Keep ECOS Team between the letter and In Brief")
        check_founders(entry)
    lead = by_id[issue["cover_story"]]
    feature = by_id["retrosoc"]
    # Earlier editions put R1 directly after the cover story.
    projects = [row for row in issue["articles"] if row.get("toc_group") == "projects"]
    external = [r for r in projects if r.get("project_group") == "external"]
    projects = [r for r in projects if r not in external]
    tour_pages = external[0].get("tour_guide", {}).get("pages", 0) if external else 0
    if external:
        order = legacy_tour or tuple(TOUR)
        if tour_pages:
            for stop in external:
                coords = stop.get("route_point")
                require(isinstance(coords, list) and len(coords) == 2
                        and all(type(v) in (int, float) for v in coords)
                        and -180 <= coords[0] <= 180 and -90 <= coords[1] <= 90,
                        f"Invalid World Tour coordinates for {stop['id']}")
        require("osoc" in by_id and tuple(a["id"] for a in external) == order
                and all(a["city"] == TOUR[a["id"]] and a["template"] == "spotlight" and a["in_toc"]
                        and a["author"] == "editors" and a["section"] == "Project Spotlight"
                        and a["pages"] == 8 and a["page"] == by_id["osoc"]["page"] + by_id["osoc"]["pages"] + tour_pages + 8 * i
                        for i, a in enumerate(external)), "Check external project order, cities and article budgets")
    following = lead["page"] + lead["pages"]
    if "ics55" in by_id:
        kit = by_id["ics55"]
        expected = [kit, feature]
        if "ecc" in by_id:
            ecc = by_id["ecc"]
            if "project_guide" in ecc:
                following += ecc["project_guide"]["pages"]
                require(all(p.get("project_group") == "ecos" for p in projects),
                        "Check the six current ECOS project assignments")
            require(ecc["page"] == following and ecc["pages"] == 12 and ecc["author"] == "editors"
                    and [p["offset"] for p in ecc["chapters"]] == [0, 6], "Check ECC after the cover story")
            expected.insert(0, ecc)
            following += ecc["pages"]
            for position, (key, previous) in enumerate((("studio", "ecc"), ("factory", "studio")), 1):
                if key in by_id:
                    row = by_id[key]
                    require(row["author"] == "editors" and row["page"] == following
                            and row["pages"] == (10 if key == "factory" and not legacy_factory else 6)
                            and expected[position - 1]["id"] == previous,
                            f"Check the page count and reading order of {key}")
                    expected.insert(position, row)
                    following += row["pages"]
        if "osoc" in by_id:
            osoc = by_id["osoc"]
            expected.append(osoc)
            require(osoc["author"] == "editors" and osoc["pages"] == 6
                    and osoc["page"] == feature["page"] + feature["pages"]
                    and by_id["physical-design"]["page"] == osoc["page"] + osoc["pages"] + tour_pages + sum(a["pages"] for a in external) + 2,
                    "Keep the OSOC feature between R1 and the Classroom opener")
        require(projects == expected and kit["page"] == following and kit["pages"] == 2
                and all(a["section"] == "Project Spotlight" and a["template"] == "spotlight"
                        and a["toc_group"] == "projects" and a["in_toc"] for a in projects),
                "Keep Project Spotlight together after the cover story")
        following += kit["pages"]
    else:
        require(not projects, "Missing ICsprout story in Project Spotlight")
    require(feature["page"] == following, "Check the R1 start")
    offsets = [c["offset"] for c in feature["chapters"]]
    require(offsets == sorted(set(offsets)) and offsets[0] == 0 and offsets[-1] < feature["pages"]
            and all(n % 2 == 0 for n in offsets), "Invalid R1 chapter targets")
    for row in by_id.values():
        require(row["stage"] in STAGES, f"Unknown editorial stage for {row['id']}")
        if STAGES.index(row["stage"]) >= STAGES.index("technically-reviewed"):
            require(row.get("technical_review"), f"Missing review evidence for {row['id']}")
    if issue["status"] == "reviewed" and issue["id"] == "000":
        require_frozen(issue)


def require_frozen(issue):
    desk = issue.get("editorial", {})
    require(desk.get("stage") == "frozen" and issue.get("publication_date")
            and all(row["stage"] == "frozen" and row["technical_review"] for row in issue["articles"]),
            "Issue 000 needs a dated editorial freeze and article reviews")
    evidence = desk.get("cover_verification", {})
    require(set(evidence) == {"PLL", "RAM MACROS", "STANDARD CELLS", "PAD RING"}
            and all(isinstance(x, str) and x.strip() for x in evidence.values()),
            "All four die annotations need design evidence")
    if "layout_caption" in issue["articles"][0]:
        record = desk.get("tapeout_evidence")
        require(isinstance(record, str) and record.strip(),
                "The first tapeout claim needs a matching ECOS confirmation record")


def check_people(roster, issue, credits):
    """Only real editors may author articles. Guest placeholders stay in the directory."""
    staff = roster["editors"]
    guests = roster["contributors"]
    ids = index(staff + guests, "person")
    require(roster["schema_version"] == 1 and staff and guests, "Incomplete directory")
    require(ids.isdisjoint(a["id"] for a in issue["authors"]), "Collectives and people need distinct IDs")
    by_id = {p["id"]: p for p in staff}
    articles = issue["articles"]
    for row in articles:
        if "byline_offset" in row:
            offset = row["byline_offset"]
            require(row["author"] in by_id and type(offset) is int and 0 <= offset < row["pages"],
                    "The author introduction must be inside the signed article")
        if row["author"] in ids:
            require(row["author"] in by_id and row["id"] in by_id[row["author"]].get("bylines", {}),
                    "Only registered editors can have a personal byline")
    for p in staff:
        stories = [a["id"] for a in articles if a["author"] == p["id"]]
        bios = p.get("bylines", {})
        require(set(bios) == set(stories), "Check article assignments against editor profiles")
        for n, key in enumerate(stories):
            bio = bios[key]
            require(bio["format"] == ("short" if n else "full"), "Use a full introduction only once")
            words = sum(len(item.split()) for item in (p["name"], p["role"], p["organization"], bio["text"]))
            require((20 <= words <= 30) if n else (38 <= words <= 45), "Check introduction length")
        if bios:
            require(p["avatar_type"] in ("selected", "github", "initials"),
                    "Named authors need a portrait or initials")
        if p.get("avatar") and bios:
            uses = next((set(a["used_in"]) for a in credits["assets"] if a["id"] == p["avatar"]), set())
            require(uses == set(stories) | {"people"}, "Check every portrait use")
    art = {a["id"]: a for a in credits["assets"] if "people" in a["used_in"]}
    selected = set()
    for group, entries in (("editor", staff), ("contributor", guests)):
        for person in entries:
            require(person["group"] == group and all(person.get(key) for key in
                    ("name", "role", "organization", "publication_consent")), "Incomplete person record")
            avatar = person["avatar"]
            style = person["avatar_type"]
            if issue["id"] == "000" and (issue["status"] == "reviewed"
                                         or issue["editorial"]["stage"] == "frozen"):
                require(not person["placeholder"] and style != "skeleton"
                        and person["publication_consent"] == "confirmed", "Resolve contributor placeholders")
            if style == "initials":
                require(group == "editor" and avatar is None and not person["placeholder"]
                        and not person.get("github") and re.fullmatch("#[A-F0-9]{6}", person["avatar_color"])
                        and person["initials"] == "".join(s[0] for s in person["name"].split()).upper(),
                        "Use the editor's own initials without an account link")
                if issue["id"] == "000" and (issue["status"] == "reviewed" or issue["editorial"]["stage"] == "frozen"):
                    require(person.get("initials_approved") is True, "Confirm initials before publication")
                continue
            if style == "skeleton":
                require(group == "editor" and avatar is None and not person["placeholder"],
                        "A skeleton represents a real editor awaiting a portrait")
                continue
            require(avatar in art and avatar not in selected, "Missing or repeated portrait")
            selected.add(avatar)
            if person["placeholder"]:
                require(group == "contributor" and style == "pixel" and art[avatar].get("fictional")
                        and not person.get("github") and not person.get("pull_request"),
                        "Never link fictional profiles to real accounts")
            else:
                require(not art[avatar].get("fictional") and style in ("selected", "github"),
                        "Choose a real portrait for the named person")
                if group == "contributor":
                    require(style == "github" and re.fullmatch(
                        r"https://github\.com/retroSoC/blit/pull/[1-9]\d*", person.get("pull_request") or ""),
                        "Record the contributor's Blit pull request")
                if style == "github":
                    require(person.get("github") == art[avatar].get("source_url")
                            and re.fullmatch(r"https://github\.com/[A-Za-z0-9-]+", person.get("github") or ""),
                            "Mismatched portrait profile")
    require(selected == set(art), "Unused directory art")


def records(number, edition, *, historical=False):
    directory = check_issue(number)
    issue = read_json(file(directory / "issue.json", directory))
    credits = read_json(file(directory / "credits.json", directory))
    require(issue["schema_version"] == credits["schema_version"] == 1, "Unknown schema version")
    require(issue["id"] == number, "Directory and issue ID disagree")
    count = issue["expected_pages"]
    require(type(count) is int and count > 0, "Invalid expected page count")
    legacy = historical and count == 8 and "cover_story" not in issue
    before_inserts = historical and count == 32
    legacy_factory = historical and count == 197
    legacy_tour = {235: FOUR_STOPS, 251: SIX_STOPS}.get(count) if historical else None
    has_spotlight = any(row.get("id") == "retrosoc" for row in issue["articles"])
    if number == "000" and not legacy:
        prior = historical and "editorial" not in issue
        require((prior or (has_spotlight and "editorial" in issue)) and
                issue["language"] == "en" and issue["status"] in ("prototype", "reviewed"),
                "Issue 000 requires an English plan and the R1 spotlight")
    if "cover_story" in issue or (number == "000" and not legacy):
        check_plan(issue, before_inserts=before_inserts, legacy_factory=legacy_factory, legacy_tour=legacy_tour)
    articles = issue["articles"]
    if number == "000" and not historical:
        require(any(a["template"] == "founders" and "collections" in a for a in articles),
                "Missing ECOS Team chip wall")
    ids = index(articles, "article")
    authors = index(issue["authors"], "author")
    sources = index(issue["sources"], "source")
    assets = index(credits["assets"], "asset")
    required = {".typst-version", "fonts/manifest.json"}
    require(articles and articles[0]["page"] == 1, "First article must start on the cover")
    for name in ("main.typ", "issue.json", "credits.json"):
        required.add(file(directory / name, directory))
    if number == "000" and not historical:
        require({"annual-picks", "espressif"} <= ids, "Missing annual guide or Espressif profile")
        require("ecos-milestones" in ids, "Missing ECOS milestones")
        require("people" in ids, "Missing team and contributor directory")
        require("ecc" in ids, "Missing ECOS Chip Compiler in Project Spotlight")
        require(any("project_guide" in row for row in articles), "Missing ECOS project guide")
        require({"studio", "factory"} <= ids, "Missing ECOS product tour in Project Spotlight")
        require("ics55" in ids, "Missing ICsprout story in Project Spotlight")
        require(set(TOUR) <= ids, "Missing World Tour stop")
        require(any("tour_guide" in row for row in articles), "Missing World Tour opening")
        require("osoc" in ids, "Missing One Student One Chip in Project Spotlight")
        require(any("opener" in a for a in articles), "Missing section openers")
        require("layout_caption" in articles[0], "Missing cover layout caption")
    if number == "000" and not historical:
        require("physical-design" in ids, "Missing physical design series preview")
    if "physical-design" in ids:
        series = next(a for a in articles if a["id"] == "physical-design")
        hero = series.get("hero_art", "city-illustration" if historical else None)
        illustration = next((a for a in credits["assets"] if a["id"] == hero), {})
        require(illustration.get("storage") == "github-release" and kind(illustration) == "release"
                and illustration["used_in"] == ["physical-design", "credits"],
                "The city illustration needs a pinned release and both credits")
        if "hero_art" in series:
            width = series.get("hero_width_mm")
            require(hero == "city-illustration-final" and (width == 142 or (historical and width == 134))
                    and illustration.get("creator") == "Yuchi Miao"
                    and illustration.get("credit_text") == "AI-assisted illustration by Yuchi Miao"
                    and illustration.get("license") == "CC-BY-4.0",
                    "Check the selected city artwork, credit and print width")
        path = file(directory / "course-outline.json", directory)
        required.add(path)
        course = read_json(path)
        group = [row for row in articles if row["template"] == "classroom"]
        require([r["id"] for r in group] == ["physical-design", "classroom"] and
                group[0]["title"] == course["series"] and group[0]["pages"] == 4 and
                group[0].get("byline_offset") == 1 and group[0]["author"] == "yuchi-miao"
                and "prelude" in group[1],
                "Check the Classroom preview and algorithm lesson order")
        stops = course["stops"]
        require([s["leaf"] for s in stops] == [2, 2, 2, 3, 3] and
                len({s["landmark"] for s in stops}) == len({s["title"] for s in stops}) == 5 and
                all(0 < s["y"] < 210 and s["route"] and s["question"] for s in stops) and
                [(s["leaf"], s["y"]) for s in stops] == sorted({(s["leaf"], s["y"]) for s in stops}),
                "Check the five distinct stops in the course map")
    if "ecc" in ids:
        run = file(directory / "ecc-data.json", directory)
        required.add(run)
        check_ecc(read_json(run), credits["assets"])
    if "studio" in ids:
        check_studio_art(credits["assets"])
    if "factory" in ids:
        schedule = file(directory / "factory.json", directory)
        required.add(schedule)
        check_factory_art(read_json(schedule), credits["assets"], legacy_factory=legacy_factory)
    if "osoc" in ids:
        route = file(directory / "osoc.json", directory)
        required.add(route)
        check_osoc(read_json(route), sources, credits["assets"])
    if "ecos-milestones" in ids:
        timeline = file(directory / "milestones.json", directory)
        required.add(timeline)
        story = next(row for row in articles if row["id"] == "ecos-milestones")
        check_milestones(story, read_json(timeline), credits["assets"])
    if "people" in ids:
        roster = file(directory / "people.json", directory)
        required.add(roster)
        people = read_json(roster)
        check_people(people, issue, credits)
        staff_ids = {p["id"] for p in people["editors"] if not p["placeholder"]}
        authors.update(staff_ids)
        if number == "000" and not historical:
            named = {row["id"] for row in articles if row["author"] in staff_ids}
            expected = {"layout", "ics55", "retrosoc", "classroom", "tools", "agent-harness",
                        "blink", "hardware", "community"}
            require(named == expected | ({"physical-design"} & ids), "Check the signed articles")
    if "annual-picks" in ids:
        required.add(file(directory / "picks.typ", directory))
        boards = next(a for a in articles if a["id"] == "boards")
        if "espressif" in ids:
            required.add(file(directory / "articles/esp-mosaico.typ", directory / "articles"))
        for board in boards["chapters"]:
            require(all(board[key] in sources for key in ("official", "community", "history")),
                    f"Missing source for {board['key']}")
            require(all(name in assets or "pick-" + name in assets for name in board["photos"]),
                    f"Unknown photograph for {board['key']}")
    vectors = {}
    if has_spotlight:
        chapter = directory / "articles/retrosoc"
        path = file(chapter / "spotlight.json", chapter)
        required.add(path)
        spec = read_json(path)
        entry = next(row for row in articles if row["id"] == "retrosoc")
        require(spec["schema_version"] == 1 and len(spec["figures"]) == 38
                and re.fullmatch("[a-f0-9]{40}", spec["commit"])
                and spec["repository"] == "https://github.com/retroSoC/retroSoC"
                and entry["pages"] == 2 * len(spec["spreads"]), "Invalid R1 source or budget")
        for part in ["style.typ", *spec["parts"]]:
            required.add(file(chapter / part, chapter))
        index(spec["figures"], "R1 figure")
        vectors = {"retrosoc-" + f["id"]: f for f in spec["figures"]}
    founders = next((a for a in articles if a.get("template") == "founders"), None)
    if founders and "collections" in founders:
        from svg_asset import ECOS_MARK_SHA256
        gallery = {a["id"]: a for a in credits["assets"] if founders["id"] in a["used_in"]}
        plates = {name for group in founders["collections"] for name in group["plates"]}
        require(set(gallery) == plates | {"team-mark"} and "team-mark" not in plates
                and gallery["team-mark"]["sha256"] == ECOS_MARK_SHA256
                and len({a["sha256"] for a in gallery.values()}) == len(gallery)
                and all(kind(a) == "release" and a["creator"] == "ECOS Team"
                        and "credits" in a["used_in"] for a in gallery.values()),
                "Check founders release pins and attribution")
    external = [a for a in articles if a.get("project_group") == "external"]
    if external:
        folder = directory / "articles/tour"
        required.add(file(folder / "world.typ", folder))
        uses = {}
        for entry in external:
            path = file(folder / (entry["id"] + ".json"), folder)
            required.add(path)
            story = read_json(path)
            require(story["station"] == entry["id"] and len(story["pages"]) == entry["pages"] - 1,
                    "Incomplete tour article")
            starts = ["contents", entry["id"]] if legacy_tour == FOUR_STOPS else [entry["id"]]
            uses["tour-" + entry["photo"]] = (starts, 0)
            for offset, leaf in enumerate(story["pages"], 1):
                require(leaf["images"] and leaf["refs"] and leaf["blocks"]
                        and all(q["url"].startswith("https://") for q in leaf["refs"]),
                        "Check tour story and links")
                for pic in leaf["images"]:
                    key = "tour-" + pic["key"]
                    require(key not in uses and pic["caption"] and pic["fit"] in ("full", "cover")
                            and 0 <= pic["x"] <= 1 and 0 <= pic["y"] <= 1, "Check photo framing and identity")
                    uses[key] = ([entry["id"]], offset)
        gallery = {a["id"]: a for a in credits["assets"] if a["id"].startswith("tour-")}
        require(len(uses) == {FOUR_STOPS: 55, SIX_STOPS: 80, None: 166}[legacy_tour] and set(uses) == set(gallery)
                and len({a["sha256"] for a in gallery.values()}) == len(uses),
                "Check the external project photographs against the manuscripts")
        for key, (where, offset) in uses.items():
            art = gallery[key]
            require(art["used_in"] == where and (legacy_tour == FOUR_STOPS or art["tour_offset"] == offset),
                    f"Check the tour placement of {key}")
            if offset == 0:
                require(art["license"] in ("CC0-1.0", "Public domain", "CC-BY-4.0", "CC-BY-SA-4.0", "Pexels", "Unsplash", "CC-BY-3.0")
                        and art["license_url"].startswith("https://"), "Check the city terms")
    credited = {a["id"]: a["used_in"] for a in credits["assets"]}
    previous = 0
    for entry in articles:
        page = entry["page"]
        require(type(page) is int and previous < page <= count, f"Invalid start page: {entry['id']}")
        previous = page
        require(entry["author"] in authors, f"Unknown author: {entry['id']}")
        article = file(directory / entry["file"], directory / "articles")
        require(article not in required, f"Duplicate article file: {article}")
        required.add(article)
        if "project_guide" in entry:
            guide = entry["project_guide"]
            path = file(directory / guide["file"], directory / "articles")
            require(path not in required and guide["id"] not in ids
                    and "contents" in credited["team-mark"]
                    and all(guide["id"] in credited.get(key, []) for key in guide["art"]),
                    "Check ECOS guide sources and artwork credits")
            required.add(path)
        if "tour_guide" in entry:
            route = entry["tour_guide"]
            required.add(file(directory / route["file"], directory / "articles/tour"))
            require(all(entry["id"] in credited.get(k, []) for k in ["wordmark", *route["art"]]),
                    "Check World Tour artwork credits")
        if "prelude" in entry:
            folder = directory / "articles/openers"
            plate = file(directory / entry["prelude"]["file"], folder)
            require(plate not in required and entry["id"] in credited["search"], "Check A* map source")
            required.add(plate)
        if "opener" in entry:
            folder = directory / "articles/openers"
            design = file(directory / entry["opener"]["file"], folder)
            shared = file(folder / "common.typ", folder)
            require(design != shared and design not in required, "Duplicate opener input")
            required.update((design, shared))
            for name in ["wordmark", *entry["opener"]["art"]]:
                require(entry["id"] in credited.get(name, []),
                    f"Check opener asset {name}")
        for evidence in entry.get("evidence", []):
            required.add(file(evidence, "examples"))
        if "program" in entry:
            required.add(file(entry["program"], "examples"))
        if entry.get("in_toc") and entry["template"] not in (
                "founding", "founders", "credits", "annual-picks"):
            required.add(file(f"templates/sections/{entry['template']}.typ", "templates/sections"))
        if "example" in entry:
            for key in ("rtl", "testbench"):
                required.add(file(entry["example"][key], "examples"))
    use_sites = ids | {row["project_guide"]["id"] for row in articles if "project_guide" in row}
    for record in issue["sources"] + credits["assets"]:
        require(record["used_in"] and set(record["used_in"]) <= use_sites,
                f"Invalid article reference: {record['id']}")
    for source in issue["sources"]:
        url = urlsplit(source["url"])
        require(url.scheme in ("https", "http") and url.hostname, f"Invalid URL: {source['id']}")
    # Disposable copies change the local path, never the publisher's tag.
    borrowed = {}
    if issue.get("fixture_origin") is not None:
        require(issue["fixture_origin"] == "000" and number in {"123", "999"},
                "Only the local test editions may borrow the Issue 000 cache")
        original = read_json(file("issues/000/credits.json", "issues/000"))
        borrowed = {r["id"]: r for r in original["assets"] if r.get("storage") == "github-release"}
    active = []
    for asset in credits["assets"]:
        scope = asset.get("edition")
        require(scope in (None, "public", "private"), "Unknown asset edition")
        if scope is not None and scope != edition:
            continue
        name = asset["id"]
        if scope == "private":
            require(asset["rights_status"] == "excluded" and asset.get("sha256"),
                    f"Missing private asset controls: {name}")
            directory_for_asset = Path("references/private") / number
        else:
            require(asset["rights_status"] == "cleared" and all(asset.get(key) for key in
                    ("creator", "license", "credit_text", "modifications")),
                    f"Unresolved public credit: {name}")
            directory_for_asset = directory / "assets"
        mode = kind(asset, historical=historical)
        if mode in ("web", "release"):
            if mode == "release" and issue.get("fixture_origin"):
                require(name in borrowed, f"Unknown fixture release pin: {name}")
                origin = borrowed[name]
                check_download("000", origin)
                expected = origin["path"].replace("issues/000/", f"issues/{number}/", 1)
                require(asset == {**origin, "path": expected}, f"Modified fixture release pin: {name}")
            else:
                check_download(number, asset)
            require(confined(asset["path"], directory_for_asset).is_file(),
                    f"Missing input: {asset['path']}. Run python scripts/fetch_assets.py {number}")
        path = file(asset["path"], directory_for_asset)
        require(path not in required, f"Duplicate asset path: {path}")
        if asset.get("source_url"):
            require(asset.get("repository_and_pdf") is True and asset.get("accessed") and asset.get("sha256"),
                    f"Missing distribution evidence for {name}")
        if "size_bytes" in asset and "alternate_jpeg" not in asset:
            require(Path(path).stat().st_size == asset["size_bytes"], f"Asset size mismatch: {name}")
        if "sha256" in asset:
            require(matches_pin(asset, Path(path).stat().st_size, digest(path)), f"Asset checksum mismatch: {name}")
        if mode == "release" and path.endswith(".svg"):
            from svg_asset import inspect_svg
            details = inspect_svg(path)
            if name in vectors:
                figure = vectors.pop(name)
                require(asset["creator"] == spec["credit"] and "retrosoc" in asset["used_in"]
                        and figure["source"] in figure["inputs"] and figure["selector"]
                        and all(figure[k] == details[k] for k in ("width", "height"))
                        and all(re.fullmatch("[a-f0-9]{64}", h) for h in figure["inputs"].values()),
                        f"Check R1 source and dimensions: {name}")
        for target, view in photo_windows(asset):
            cached = file(target, directory_for_asset)
            require(cached not in required and digest(cached) == view["sha256"],
                    f"Duplicate or damaged photo window: {cached}")
            required.add(cached)
        required.add(path)
        active.append(asset)
    require(not vectors, f"Missing release figures: {sorted(vectors)}")
    return issue, active, required


def reconcile(number, required, inputs, *, complete=True):
    for path in inputs:
        if path in required or path == f"issues/{number}/layout.typ":
            continue
        if path.startswith("templates/") and path.endswith(".typ"):
            continue
        raise ValueError(f"Undeclared input: {path}")
    missing = required.difference(inputs)
    require(not complete or not missing, f"Declared inputs absent from compilation: {sorted(missing)}")


HAN = re.compile(r"[\u2e80-\u2fff\u3000-\u303f\u3100-\u312f\u31a0-\u31bf\u31c0-\u31ef"
                 r"\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\ufe30-\ufe4f\uff01-\uff60"
                 r"\U00020000-\U0002fa1f\U00030000-\U0003347f]")


def english(text, origin):
    match = HAN.search(text)
    if match:
        raise ValueError(f"Unexpected U+{ord(match[0]):04X} in {origin}")
