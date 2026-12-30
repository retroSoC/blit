# SPDX-License-Identifier: MIT
"""Exercise Issue 000 in disposable public copies. Never alter or publish the inputs."""
from pathlib import Path
import json
import os
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory
import uuid

from common import ROOT, cli, compiler, confined, digest, git, packages, parser, read_json, write_json
from pdfcheck import planned_links, LISTING_MM, article_starts, compact, inspect_pdf, listing_widths, toc_targets
from structure import require
from verify import check_images

RATIOS = {"portrait": (2, 3), "square": (1, 1), "landscape": (16, 9)}
CASES = ("baseline", "copy-25", "copy-50", "copy-100", "headline", *RATIOS,
         "code", "caption", "extra-page")
FILL = "synthetic sample for line fitting and pagination checks".split()


def expand(text, percent):
    # Only the plain body paragraphs, without inline Typst markup or headings.
    markers = []

    def longer(match):
        marker = f"PROBE{len(markers)+1:02}"
        markers.append(marker)
        n = max(1, round(len(match[0].split()) * percent / 100))
        return match[0] + " " + " ".join((FILL * n)[:n-1] + [marker])
    result = re.sub(r"(?m)^    [A-Za-z][^#\[\]\n]{80,}$", longer, text)
    require(markers, "No body paragraphs matched")
    return result, markers


def change_once(path, pattern, replacement):
    data = path.read_text(encoding="utf-8")
    updated, n = re.subn(pattern, replacement, data, flags=re.MULTILINE)
    require(n == 1, f"Unexpected fixture anchor count: {path.name} ({n})")
    path.write_text(updated, encoding="utf-8")


def perturb(root, case):
    src = root / "issues/000"
    if case == "baseline":
        return []
    if case.startswith("copy-"):
        article = src / "articles/layout.typ"
        result, markers = expand(article.read_text(encoding="utf-8"), int(case.split("-")[1]))
        article.write_text(result, encoding="utf-8")
        return markers
    if case == "headline":
        issue = read_json(src / "issue.json")
        feature = next(row for row in issue["articles"] if row["id"] == "layout")
        feature["title"] += " " + " ".join(FILL * 2) + " ENDTITLE"
        issue["articles"][0]["title"] = feature["title"]
        write_json(src / "issue.json", issue)
        return ["ENDTITLE"]
    if case in RATIOS:
        w, h = [100 * s for s in RATIOS[case]]
        svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">'
               f'<title>Synthetic {case} fixture</title>'
               f'<rect x="5" y="5" width="{w-10}" height="{h-10}" fill="#c7dbe6" '
               'stroke="#a03642" stroke-width="10"/>'
               f'<path d="M0 0L{w} {h}M0 {h}L{w} 0" stroke="#493788" stroke-width="4"/>'
               f'<circle cx="{w/2}" cy="{h/2}" r="{min(w,h)/4}" fill="#ffd94b"/></svg>')
        (src / "assets/die.svg").write_text(svg, encoding="utf-8")
        if (src / "credits.json").exists():
            # Exercise an editorial window, never replace the approved ECOS input.
            credits = read_json(src / "credits.json")
            record = next(a for a in credits["assets"] if a["id"] == "klayout")
            record["path"] = "issues/000/assets/die.svg"
            record.pop("sha256", None)
            record.pop("size_bytes", None)
            write_json(src / "credits.json", credits)
        return []
    if case == "code":
        token = "CODESTART" + "0123456789" * 12 + "CODEEND"
        with (root / "examples/blink/blink.v").open("a", encoding="utf-8") as f:
            f.write("// " + token + "\n")
        return [token]
    if case == "caption":
        change_once(src / "articles/blink.typ", r'^(  #cap\("A"\)\[.*)\]$',
                    lambda m: m[1] + " " + " ".join(FILL * 12) + " ENDCAPTION]")
        return ["ENDCAPTION"]
    require(case == "extra-page", "Unknown stress case")
    change_once(src / "main.typ", r"^  include entry.file$",
                '  if entry.id == "layout" { [SYNTHETICPAGE]; pagebreak() }\n  include entry.file')
    return ["SYNTHETICPAGE"]


def analyze(issue, doc, markers):
    pages = doc["pages"]
    texts = [compact(page["text"]) for page in pages]
    flags = []
    if len(pages) != issue["expected_pages"]:
        flags.append("page-count")
    missing = [s for s in markers if compact(s) not in "".join(texts)]
    if missing:
        flags.append("missing-marker")
    if any(page["outside"] for page in pages):
        flags.append("text-origin")
    # The facing-page imprint occupies its own line. Keep line boundaries
    # for the start detector, as the build and PDF verifier do.
    starts = article_starts(issue, [page["text"] for page in pages])
    destinations = toc_targets(pages)
    actual = {row["id"]: pos for row, pos in zip(issue["articles"][2:], starts) if row["in_toc"]}
    if destinations != planned_links(issue, actual):
        flags.append("contents-targets")
    if any(i and (i - r["page"]) % 2 for i, r in zip(starts, issue["articles"][2:])):
        flags.append("spread-parity")
    if "ENDCAPTION" in markers and not any("endcaption" in text and "limitr" in text for text in texts):
        flags.append("caption-detached")
    if "ENDCAPTION" in markers and not any("moduleblink" in t and "endmodule" in t for t in texts):
        flags.append("listing-split")
    if "ENDCAPTION" in markers and not any("writethedivider" in t and "moduleblink" in t for t in texts):
        flags.append("listing-detached")
    return dict(pages=len(pages), article_starts=starts, destinations=destinations,
                missing_markers=missing, flags=flags)


FIXTURE = ROOT / "tests/fixtures/reflow"


def apply_edit(src, extend):
    """Apply a complete change of story in a temporary edition only."""
    edit = read_json(FIXTURE / "edit.json")
    require(src.name == edit["id"] == "999" and edit["status"] == "rehearsal",
            "Expected an isolated Issue 999 rehearsal")
    issue = read_json(src / "issue.json")
    for field in ("id", "title", "status"):
        issue[field] = edit[field]
    issue["fixture_origin"] = "000"
    entries = {entry["id"]: entry for entry in issue["articles"]}
    feature = entries[issue["cover_story"]]
    feature.update(edit["feature"])
    entries["cover"]["title"] = feature["title"]
    story = (FIXTURE / "feature.typ").read_text(encoding="utf-8")
    if extend:
        story += (FIXTURE / "extension.typ").read_text(encoding="utf-8")
        feature["pages"] += 2
        issue["expected_pages"] += 2
        for row in entries.values():
            if row["page"] > feature["page"]:
                row["page"] += 2
    # Exchange the four introductory pages. Keep the closing field exercises
    # in the expanded story and permit the two-page paper exercise in between.
    current = (src / feature["file"]).read_text(encoding="utf-8")
    shared, opening, _ = current.partition("#article-page(a.section")
    if not opening:
        shared, opening, _ = current.partition("#page-body(a.section")
    _, marker, tail = current.partition('#panel-title("03"')
    require(opening and marker, "Check the cover story exercise boundaries")
    story += "\n#pagebreak(weak:true)\n" + shared + "#leaf[\n  " + marker + tail
    write_json(src / "issue.json", issue)
    (src / feature["file"]).write_text(story, encoding="utf-8")
    shutil.copyfile(FIXTURE / "route.svg", src / "assets/route.svg")

    credits = read_json(src / "credits.json")
    # Preserve shared art for the closing pages. Only the public edition is rehearsed.
    assets = [row for row in credits["assets"]
              if row.get("edition") != "private"]
    for row in assets:
        row["path"] = row["path"].replace("issues/000/", "issues/999/")
    credits["assets"] = [*assets, edit["asset"]]
    write_json(src / "credits.json", credits)


def check_details(image, page):
    """Look for the M1 band and the two different centers in the paired crops."""
    # The 66 mm panels start 16 and 86 mm from the left. Let the crops move
    # vertically when the headline changes. Read only solid interiors.
    scale = image.width / 168
    for x, site, middle in ((49, "X", (187, 216, 148)), (119, "Y", (77, 54, 136))):
        xs = [round((x + dx) * scale) for dx in (-10, 0, 10)]
        gold = (255, 227, 103)
        found = any([image.getpixel((px, y)) for px in xs] == [gold, middle, gold]
                    for y in range(image.height // 2))
        require(found, f"Check the {site} detail on page {page}. Missing M1 or wrong crossing center.")


def check_feature(doc, out, start, extend):
    from PIL import Image
    width = len(str(len(doc["pages"])))
    with Image.open(out / f"pages/page-{start+1:0{width}}.png") as image:
        check_details(image.convert("RGB"), start+1)
    # The rehearsal uses one source line per prose paragraph. Check text from
    # those lines in its assigned section, without adding visible test tokens.
    split = re.compile(r"#pagebreak\(weak:\s*true\)")
    sections = split.split((FIXTURE / "feature.typ").read_text(encoding="utf-8"))
    require(len(sections) == 4, "Expected four feature sections")
    if extend:
        sections += split.split((FIXTURE / "extension.typ").read_text(encoding="utf-8"))[1:]
        require(len(sections) == 6, "Expected two continuation pages")
    checked = 0
    for page, source in enumerate(sections, start):
        text = compact(doc["pages"][page - 1]["text"])
        paragraphs = re.findall(r"(?m)^ +([A-Z].{55,})$", source)
        require(paragraphs, f"No prose paragraphs on rehearsal page {page}")
        for paragraph in paragraphs:
            plain = re.sub(r"#code\[(.*?)\]", r"\1", paragraph.replace("*", ""))
            require(compact(plain) in text, f"Check page {page} near {plain[:40]!r}")
            checked += 1
    return checked


def run_case(case, dest, binary):
    rehearsal = case in ("replacement", "rehearsal")
    extend = case == "rehearsal"
    number = "999" if rehearsal else "000"
    with TemporaryDirectory() as tmp:
        root = Path(tmp)
        src = root / "issues" / number
        for name in ("templates", "examples", "fonts"):
            shutil.copytree(ROOT / name, root / name)
        shutil.copytree(ROOT / "issues/000", src)
        (root / "scripts").mkdir()
        for name in ("common", "asset_records", "svg_asset", "structure", "publish", "build", "verify", "pdfcheck"):
            shutil.copyfile(ROOT / f"scripts/{name}.py", root / f"scripts/{name}.py")
        for name in (".typst-version", "requirements.txt"):
            shutil.copyfile(ROOT / name, root / name)
        if rehearsal:
            origin = root / "issues/000"
            origin.mkdir()
            shutil.copyfile(src / "credits.json", origin / "credits.json")
            apply_edit(src, extend)
            markers = []
        else:
            markers = perturb(root, case)
        cmd = [sys.executable, "-B", "scripts/build.py", number, "--json"]
        if case != "baseline" and not rehearsal:
            cmd.append("--draft")
        env = dict(os.environ, TYPST=str(binary), PYTHONIOENCODING="utf-8",
                   PYTHONPATH=os.pathsep.join(map(str, sys.path)))
        proc = subprocess.run(cmd, cwd=root, env=env, text=True, encoding="utf-8",
                              capture_output=True, timeout=210)
        require(proc.returncode == 0, f"{case}: {proc.stdout or proc.stderr}")
        out = root / "build" / number
        if rehearsal:
            verified = subprocess.run([sys.executable, "-B", "scripts/verify.py", number, "--json"],
                                      cwd=root, env=env, text=True, encoding="utf-8",
                                      capture_output=True, timeout=210)
            require(verified.returncode == 0 and not json.loads(verified.stdout)["warnings"],
                    f"Rehearsal verification: {verified.stdout or verified.stderr}")
        pdf = out / f"blit-{number}.pdf"
        doc = inspect_pdf(pdf)
        check_images(out, doc["pages"])
        issue = read_json(src / "issue.json")
        info = analyze(issue, doc, markers)
        if rehearsal:
            start = next(a["page"] for a in issue["articles"] if a["id"] == issue["cover_story"])
            info["checked_paragraphs"] = check_feature(doc, out, start, extend)
        info["markers"] = len(markers)
        info["warnings"] = read_json(out / "build-info.json")["warnings"]
        info["pdf_sha256"] = digest(pdf)
        if case == "code":
            info["line_mm"] = round(listing_widths("// " + markers[0], root)[0], 2)
            if info["line_mm"] > LISTING_MM:
                info["flags"].append("line-width-risk")
        if rehearsal or case == "baseline":
            require(not info["flags"] and not info["warnings"], f"Invalid {case}: {info}")
        shutil.copytree(out, dest, ignore=shutil.ignore_patterns(".writer.lock"), copy_function=shutil.copyfile)
        return info


def stress(args):
    packages()
    binary, version = compiler()
    output = confined(Path("build/000/stress") / uuid.uuid4().hex, "build/000/stress")
    output.mkdir(parents=True)
    purpose = "local-editorial-rehearsal" if args.rehearsal else "isolated-synthetic-reflow"
    status = git("status", "--porcelain")
    report = dict(purpose=purpose, revision=git("rev-parse", "HEAD"),
                  dirty=bool(status) if status is not None else None, compiler=version, cases={})
    cases = ("baseline", "replacement", "rehearsal") if args.rehearsal else CASES
    for case in cases:
        result = run_case(case, output / case, binary)
        report["cases"][case] = result
        write_json(output / "report.json", report)
    return dict(message=f"Review {len(cases)} renderings under {output}", report=str(output / "report.json"),
                findings={k: v["flags"] for k, v in report["cases"].items()}, review_required=True)


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    options.add_argument("--rehearsal", action="store_true",
                         help="Check the control, replacement and two-page expansion")
    cli(options, stress)
