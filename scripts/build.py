# SPDX-License-Identifier: MIT
"""Build a Blit issue from the repository root using the pinned Typst CLI."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import re
import shutil
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
if (ROOT / ".local/deps").is_dir():
    sys.path.insert(0, str(ROOT / ".local/deps"))
try:
    import pypdf
    from PIL import Image
except ImportError:
    sys.exit("Install dependencies with python -m pip install -r requirements.txt")


def read_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def git(*args):
    if not shutil.which("git"):
        return None
    p = subprocess.run(["git", *args], capture_output=True, text=True, encoding="utf-8")
    return p.stdout.strip() if p.returncode == 0 else None


def validate(issue, assets, fonts):
    if not fonts:
        raise ValueError("Empty font manifest")
    for font in fonts:
        for path, checksum in [("path", "sha256"), ("license_path", "license_sha256")]:
            if digest(font[path]) != font[checksum]:
                raise ValueError(f"Checksum mismatch: {font[path]}")
    on_disk = {p.as_posix() for p in Path("fonts").rglob("*")
               if p.suffix.lower() in (".ttf", ".otf", ".ttc", ".otc")}
    if on_disk != {f["path"] for f in fonts}:
        raise ValueError("Font directory and manifest disagree")
    for a in assets:
        if a.get("edition") != "private" and a["rights_status"] != "cleared":
            raise ValueError(f"Unresolved public asset: {a['id']}")
        if not Path(a["path"]).is_file():
            raise ValueError(f"Missing asset: {a['path']}")
        if "sha256" in a and digest(a["path"]) != a["sha256"]:
            raise ValueError(f"Asset checksum mismatch: {a['id']}")
    for article in issue["articles"]:
        if not (Path("issues") / issue["id"] / article["file"]).is_file():
            raise ValueError(f"Missing article: {article['file']}")


def previews(pages, dest):
    # Pair physical pages, irrespective of any printed page counter.
    (dest / "spreads").mkdir()
    with Image.open(pages[0]) as first:
        w, h = first.size
    thumb_w = 320
    thumb_h = round(h * thumb_w / w)
    overview = Image.new("RGB", (4 * (thumb_w + 12) + 12,
                         ((len(pages) + 3) // 4) * (thumb_h + 12) + 12), "#dedbe3")
    for i, path in enumerate(pages):
        with Image.open(path) as im:
            if im.size != (w, h):
                raise ValueError(f"Inconsistent page size: {path.name}")
            overview.paste(im.resize((thumb_w, thumb_h), Image.Resampling.LANCZOS),
                           (12 + i % 4 * (thumb_w + 12), 12 + i // 4 * (thumb_h + 12)))
            if i % 2 and i + 1 < len(pages):
                pair = Image.new("RGB", (2 * w, h))
                pair.paste(im, (0, 0))
                with Image.open(pages[i + 1]) as right:
                    pair.paste(right, (w, 0))
                pair.save(dest / "spreads" / f"{i+1:02}-{i+2:02}.png")
    overview.save(dest / "overview.png")


def build(args):
    os.chdir(ROOT)
    if not re.fullmatch(r"[0-9]{3}", args.issue):
        raise ValueError("Use a three-digit issue ID")
    src = Path("issues") / args.issue
    issue = read_json(src / "issue.json")
    if issue["id"] != args.issue:
        raise ValueError("Directory and issue ID disagree")
    edition = "private" if args.private_cover else "public"
    out = Path("build") / args.issue
    if args.private_cover:
        out /= "private"
    required = Path(".typst-version").read_text().strip()
    typst = (shutil.which(os.environ["TYPST"]) if "TYPST" in os.environ
             else shutil.which("typst") or shutil.which("typst", path=".local/bin"))
    if not typst:
        raise ValueError(f"Install Typst {required} on PATH or set TYPST to its executable")
    version = subprocess.check_output([typst, "--version"], text=True).strip()
    if version.split()[:2] != ["typst", required]:
        raise ValueError(f"Expected Typst {required}, found {version}")
    fonts = read_json("fonts/manifest.json")["fonts"]
    assets = [a for a in read_json(src / "credits.json")["assets"]
              if a.get("edition", edition) == edition]
    validate(issue, assets, fonts)
    revision = git("rev-parse", "--verify", "HEAD")
    status = git("status", "--porcelain")
    dirty = bool(status) if status is not None else None
    label = revision[:12] if revision else ("uncommitted" if status is not None else "unversioned")
    if revision and dirty:
        label += " + edits"
    if "SOURCE_DATE_EPOCH" in os.environ:
        epoch, policy = int(os.environ["SOURCE_DATE_EPOCH"]), "SOURCE_DATE_EPOCH"
    elif revision:
        epoch, policy = int(git("show", "-s", "--format=%ct", "HEAD")), "commit"
    else:
        epoch, policy = issue["prototype_epoch"], "prototype_epoch"
    report = dict(issue=args.issue, edition=edition, draft=args.draft, revision=revision,
                  dirty=dirty, branch=git("branch", "--show-current"), timestamp=epoch,
                  timestamp_source=policy, typst=version, typst_sha256=digest(typst),
                  python=platform.python_version(), pypdf=pypdf.__version__, pillow=Image.__version__,
                  fonts=fonts, assets=[a["id"] for a in assets], commands=[], warnings=[])
    command = [typst, "compile", "--root", ".", "--font-path", "fonts",
               "--ignore-system-fonts", "--ignore-embedded-fonts", "--deps", "-",
               "--creation-timestamp", str(epoch), "--input", f"edition={edition}",
               "--input", f"revision={label}", "--diagnostic-format", "short"]
    out.mkdir(parents=True, exist_ok=True)
    # Never count PNGs left by a previous draft or mix private and public pages.
    with TemporaryDirectory(dir=ROOT / out) as temp:
        work = Path(temp).relative_to(ROOT)
        pdf = work / f"blit-{args.issue}.pdf"
        (work / "pages").mkdir()
        for flags, target in [([], pdf), (["--ppi", "120"], work / "pages/page-{0p}.png")]:
            cmd = command + flags + [str(src / "main.typ"), str(target)]
            result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
            report["commands"].append(dict(argv=cmd, exit_code=result.returncode))
            if result.stderr:
                print(result.stderr, file=sys.stderr, end="")
                report["warnings"].extend(result.stderr.splitlines())
            if result.returncode or re.search(r"unknown font|missing glyph|no glyph|could not find.*font",
                                              result.stderr, re.I):
                raise ValueError("Typst compilation or font resolution failed")
            inputs = sorted(Path(name.removeprefix("\\\\?\\")).resolve().relative_to(ROOT).as_posix()
                            for name in json.loads(result.stdout)["inputs"])
            if not args.private_cover and any(p.startswith("references/private/") for p in inputs):
                raise ValueError("Public build used private reference material")
            current = {p: digest(p) for p in inputs}
            if "inputs" in report and current != report["inputs"]:
                raise ValueError("Source changed during compilation")
            report["inputs"] = current
        pages = sorted((work / "pages").glob("page-*.png"), key=lambda p: int(p.stem[5:]))
        count = len(pypdf.PdfReader(pdf).pages)
        if not count or [int(p.stem[5:]) for p in pages] != list(range(1, count + 1)):
            raise ValueError("PDF page count and numbered PNGs disagree")
        expected = issue["expected_pages"]
        if count != expected:
            msg = f"Expected {expected} pages, rendered {count}"
            if not args.draft:
                raise ValueError(msg)
            report["warnings"].append(msg)
            print(f"DRAFT: {msg}", file=sys.stderr)
        previews(pages, work)
        report.update(pages=count, expected_pages=expected, pdf_sha256=digest(pdf))
        (work / "build-info.json").write_text(json.dumps(report, ensure_ascii=False, indent=2)
                                               + "\n", encoding="utf-8", newline="\n")
        for folder, pattern in (("pages", "page-*.png"), ("spreads", "[0-9]*-[0-9]*.png")):
            (out / folder).mkdir(exist_ok=True)
            for old in (out / folder).glob(pattern):
                if not (work / folder / old.name).exists():
                    old.unlink()
        for f in work.rglob("*"):
            if f.is_file():
                # Copy first so Windows inherits the output folder's access rights.
                dest = out / f.relative_to(work)
                staged = dest.with_suffix("." + work.name + ".tmp")
                shutil.copyfile(f, staged)
                staged.replace(dest)
        print(f"{version} | {edition} | {count} pages | {out / pdf.name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("issue")
    parser.add_argument("--draft", action="store_true", help="Allow a page-count mismatch only")
    parser.add_argument("--private-cover", action="store_true", help="Local proof with private artwork")
    try:
        build(parser.parse_args())
    except (ValueError, OSError, KeyError, subprocess.CalledProcessError, pypdf.errors.PdfReadError) as error:
        sys.exit(f"Build failed: {error}")
