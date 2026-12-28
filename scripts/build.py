# SPDX-License-Identifier: MIT
"""Build a Blit issue using the pinned Typst CLI."""
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
from tempfile import TemporaryDirectory

from common import (ROOT, check_issue, cli, compiler, digest, fonts, git, output_path,
                    packages, parser, write_json)
from publish import install
from structure import reconcile, records


def previews(pages, dest):
    from PIL import Image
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
            elif i and not i % 2:
                # The right page has already been decoded for the overview.
                pair.paste(im, (w, 0))
                pair.save(dest / "spreads" / f"{i:02}-{i+1:02}.png")
                pair.close()
    overview.save(dest / "overview.png")


def build(args):
    packages()
    from PIL import Image
    import pypdf

    src = check_issue(args.issue)
    edition = "private" if args.private_cover else "public"
    out = output_path(args.issue, args.private_cover, args.out_dir)
    binary, version = compiler()
    typst = str(binary)
    font_records = fonts()
    issue, assets, required = records(args.issue, edition)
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
                  fonts=font_records, assets=[a["id"] for a in assets], commands=[], warnings=[])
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

        def render(target, flags):
            cmd = command + flags + [str(src / "main.typ"), str(target)]
            result = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
            report["commands"].append(dict(argv=cmd, exit_code=result.returncode))
            if result.stderr:
                if not args.json:
                    print(result.stderr, file=sys.stderr, end="")
                report["warnings"].extend(result.stderr.splitlines())
            if result.returncode or re.search(r"unknown font|missing glyph|no glyph|could not find.*font",
                                              result.stderr, re.I):
                raise ValueError(f"Typst compilation or font resolution failed: {result.stderr.strip()}")
            inputs = sorted(Path(name.removeprefix("\\\\?\\")).resolve().relative_to(ROOT).as_posix()
                            for name in json.loads(result.stdout)["inputs"])
            if not args.private_cover and any(p.startswith("references/private/") for p in inputs):
                raise ValueError("Public build used private reference material")
            reconcile(args.issue, required, inputs, complete=False)
            current = {p: digest(p) for p in inputs}
            if "inputs" in report and current != report["inputs"]:
                raise ValueError("Source changed during compilation")
            report["inputs"] = current
        render(pdf, [])
        document = pypdf.PdfReader(pdf)
        count = len(document.pages)
        if not count:
            raise ValueError("PDF page count and numbered PNGs disagree")
        expected = issue["expected_pages"]

        def count_error():
            msg = f"Expected {expected} pages, rendered {count}"
            if args.issue == "000" or issue.get("status") == "rehearsal":
                from pdfcheck import start_errors
                errors = start_errors(issue, [page.extract_text() for page in document.pages])
                if errors:
                    msg += ". Article starts: " + ", ".join(errors)
            return msg

        # A strict mismatch cannot be installed. Keep all PDF diagnostics.
        if count != expected and not args.draft:
            raise ValueError(count_error())
        render(work / "pages/page-{0p}.png", ["--ppi", "120"])
        pages = sorted((work / "pages").glob("page-*.png"), key=lambda p: int(p.stem[5:]))
        if [int(p.stem[5:]) for p in pages] != list(range(1, count + 1)):
            raise ValueError("PDF page count and numbered PNGs disagree")
        if count != expected:
            msg = count_error()
            report["warnings"].append(msg)
            if not args.json:
                print(f"DRAFT: {msg}", file=sys.stderr)
        else:
            reconcile(args.issue, required, report["inputs"])
        previews(pages, work)
        report.update(pages=count, expected_pages=expected, pdf_sha256=digest(pdf))
        report["outputs"] = {p.relative_to(work).as_posix(): digest(p)
                             for p in work.rglob("*") if p.is_file()}
        write_json(work / "build-info.json", report)
        actual = install(work, out)
    message = f"{version} | {edition} | {count} pages | {actual / pdf.name}"
    if actual != out:
        message = f"Output busy at {out}. Previous proof retained. New proof: {actual}"
    elif (args.issue == "000" and not args.private_cover and not args.draft and not args.out_dir
          and not report["warnings"] and not os.getenv("CI") and (out / ".auto-clean").is_file()):
        try:
            from cleanup import cleanup
            message += "\n" + cleanup(apply=True)["message"]
        except (ImportError, OSError, ValueError, RuntimeError) as error:
            message += f"\nCleanup stopped: {error}"
    return dict(message=message, requested=str(out), output=str(actual), pages=count,
                warnings=report["warnings"], exit_code=3 if actual != out else 0)


if __name__ == "__main__":
    p = parser(__doc__, outputs=True)
    p.add_argument("--draft", action="store_true", help="Allow a page-count mismatch only")
    cli(p, build)
