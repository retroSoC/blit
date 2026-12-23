# SPDX-License-Identifier: MIT
"""Build local reading aids from a completed, full-resolution comparison."""
from itertools import zip_longest
import json
from pathlib import Path

from classroom_review import sheets
from common import ROOT, write_json


def overview(pages, plan, folder):
    """Lay out the candidate in reading order without cropping or splitting a spread."""
    from PIL import Image, ImageDraw, ImageFont

    count = len(pages)
    if count == plan["expected_pages"]:
        groups = sheets(plan)
        order = "facing"
    else:
        # The plan no longer identifies where the single leaves belong.
        groups = [(1,)] + [tuple(range(i, min(i + 2, count + 1))) for i in range(2, count + 1, 2)]
        order = "physical (page count differs from plan)"

    width, height = 192, 288
    gap, label = 14, 24
    cell_w, cell_h = 2 * width + gap, height + label
    columns, rows = 4, 6
    font = ImageFont.truetype(str(ROOT / "fonts/barlow/Barlow-Bold.ttf"), 15)
    views = {}
    for start in range(0, len(groups), columns * rows):
        batch = groups[start:start + columns * rows]
        used = (len(batch) + columns - 1) // columns
        sheet = Image.new("RGB", (columns * cell_w + gap, used * cell_h + gap), "#e5e7eb")
        draw = ImageDraw.Draw(sheet)
        for index, group in enumerate(batch):
            row, col = divmod(index, columns)
            x = gap + col * cell_w + (2 - len(group)) * width // 2
            y = gap + row * cell_h
            for number in group:
                with Image.open(pages[number - 1]) as page:
                    page.thumbnail((width, height), Image.Resampling.LANCZOS)
                    sheet.paste(page, (x + (width - page.width) // 2, y + (height - page.height) // 2))
                draw.text((x + width // 2, y + height + 3), str(number),
                          fill="#1c2738", font=font, anchor="mt")
                x += width
        first, last = batch[0][0], batch[-1][-1]
        name = f"overview-{first:03}-{last:03}.png"
        sheet.save(folder / name)
        views[name] = [first, last]
    return order, views


def link_changes(changes, before, after):
    """Retain exact annotations, including rectangles and internal destinations."""
    result = {}
    for number, fields in changes.items():
        if "links" in fields:
            i = int(number) - 1
            links = zip_longest(before["pages"][i]["links"], after["pages"][i]["links"])
            result[number] = [dict(index=j, before=a, after=b)
                              for j, (a, b) in enumerate(links) if a != b]
    return result


def review(result, prior, current, plan):
    """Keep the canonical receipt unchanged. Bound only the terminal projection."""
    folder = Path(result["report"]).parent
    order, views = overview(current[1], plan, folder)
    changes = result["changed_pages"]
    annotations = link_changes(changes, prior[0], current[0])
    summary = {key: result[key] for key in (
        "report", "sha256", "exit_code", "base", "head", "tested", "dirty",
        "ppi", "equivalent", "global_changes")}
    digits = len(current[1][0].stem.removeprefix("page-"))
    summary.update(page_counts=dict(base=len(prior[1]), candidate=len(current[1])),
                   pixels_equal=not any("pixels" in c or "presence" in c for c in changes.values()),
                   changed_count=len(changes), order=order, overviews=views,
                   candidate_pattern=f"candidate/page-{'N' * digits}.png")
    details = dict(changed_pages=changes, spreads=result["spreads"], annotations=annotations)
    path = folder / "review.json"
    write_json(path, {**summary, **details})
    summary["review"] = path.as_posix()
    summary["message"] = f"Equivalent: {result['equivalent']}. Review: {summary['review']}"
    summary["details_omitted"] = len(json.dumps(details)) > 2400
    if not summary["details_omitted"]:
        summary.update(details)
    return summary
