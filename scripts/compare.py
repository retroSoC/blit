# SPDX-License-Identifier: MIT
"""Compare two public renderings with fixed review-only clock and revision."""
from concurrent.futures import as_completed, ThreadPoolExecutor
from contextlib import chdir
import io
import json
import os
from pathlib import Path
import shutil
import stat
import subprocess
from tempfile import TemporaryDirectory
from threading import Event
from time import monotonic
import uuid
import zipfile

from common import (ROOT, check_issue, cli, compiler, confined, digest, fonts, git,
                    packages, parser, read_json, write_json)
from fetch_assets import fetch
from pdfcheck import inspect_pdf
from structure import reconcile, records, require


# A full issue can take over two minutes on a busy runner. Bound a stalled
# converter separately from one which is still producing new pages.
RASTER_IDLE_SECONDS = 120
RASTER_LIMIT_SECONDS = 360
RASTER_POLL_SECONDS = 5


def extract_base(revision, folder):
    # Never execute scripts or unpack links from the comparison revision.
    raw = subprocess.check_output(["git", "archive", "--format=zip", revision])
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        for item in archive.infolist():
            path = Path(item.filename)
            require(not path.is_absolute() and ".." not in path.parts
                    and not stat.S_ISLNK(item.external_attr >> 16), "Unsafe Git archive member")
        archive.extractall(folder)


def prepare_pdf(root, binary, version, issue, dest, label, epoch, *, historical=False):
    dest.mkdir()
    proof = dest / "comparison.pdf"
    with TemporaryDirectory() as staging, chdir(root):
        candidate = Path(staging) / proof.name
        require(Path(".typst-version").read_text().strip() == version.split()[1],
                "Compiler pins differ. Review manually.")
        manifest = fonts()
        _, _, required = records(issue, "public", historical=historical)
        cmd = [str(binary), "compile", "--root", ".", "--font-path", "fonts",
               "--ignore-system-fonts", "--ignore-embedded-fonts", "--deps", "-",
               "--creation-timestamp", str(epoch), "--input", "edition=public",
               "--input", f"revision={label}", f"issues/{issue}/main.typ", str(candidate)]
        proc = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
        require(proc.returncode == 0 and not proc.stderr, f"Comparison compile: {proc.stderr}")
        paths = {Path(name.removeprefix("\\\\?\\")).resolve().relative_to(root).as_posix()
                 for name in json.loads(proc.stdout)["inputs"]}
        reconcile(issue, required, paths)
        shutil.copyfile(candidate, proof)
    return proof, [f["sha256"] for f in manifest]


def convert_pages(raster, proof, stop):
    """Watch a single Poppler process in its own fresh output directory."""
    dest = proof.parent
    cmd = [raster, "-r", "120", "-png", str(proof), str(dest / "page")]
    started = progress = monotonic()
    seen = 0
    with subprocess.Popen(cmd, cwd=dest, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE) as proc:
        try:
            while True:
                try:
                    _, err = proc.communicate(timeout=RASTER_POLL_SECONDS)
                    break
                except subprocess.TimeoutExpired:
                    require(not stop.is_set(), "Comparison cancelled")
                    now = monotonic()
                    # Track new files, not writes to a single unfinished page.
                    count = sum(1 for _ in dest.glob("page-*.png"))
                    if count > seen:
                        seen, progress = count, now
                    require(now - started < RASTER_LIMIT_SECONDS,
                            f"Poppler exceeded {RASTER_LIMIT_SECONDS}s on {dest.name} ({seen} page files)")
                    require(now - progress < RASTER_IDLE_SECONDS,
                            f"Poppler stalled on {dest.name} at {seen} page files for {RASTER_IDLE_SECONDS}s")
            if proc.returncode:
                raise subprocess.CalledProcessError(proc.returncode, cmd, stderr=err)
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.communicate()


def checked_side(prepared, doc):
    proof, font_hashes = prepared
    pictures = sorted(proof.parent.glob("page-*.png"), key=lambda p: int(p.stem[5:]))
    count = len(doc["pages"])
    require(len(pictures) == count > 0, "PDF and raster counts disagree")
    require(all(int(path.stem[5:]) == number for number, path in enumerate(pictures, 1)),
            "Raster pages are missing or out of sequence")
    return doc, pictures, font_hashes


def rasterize_pair(raster, base, candidate, jobs):
    # Keep both compilations serial and finish all chdir calls before spawning
    # workers. Read PDF structure one side at a time while Poppler renders.
    sides = (base, candidate)
    stop = Event()
    if jobs == 1:
        docs = []
        for proof, _ in sides:
            docs.append(inspect_pdf(proof))
            convert_pages(raster, proof, stop)
    else:
        with ThreadPoolExecutor(max_workers=2) as pool:
            try:
                workers = [pool.submit(convert_pages, raster, proof, stop) for proof, _ in sides]
                docs = [inspect_pdf(proof) for proof, _ in sides]
                for worker in as_completed(workers):
                    worker.result()
            finally:
                stop.set()
    return tuple(checked_side(side, doc) for side, doc in zip(sides, docs))


def pixel_diff(before, after, dest, page):
    from PIL import Image, ImageChops
    with Image.open(before) as b, Image.open(after) as a:
        left, right = b.convert("RGB"), a.convert("RGB")
    if left.size != right.size:
        return "size"
    diff = ImageChops.difference(left, right)
    box = diff.getbbox()
    if box is None:
        return None
    diff.save(dest / f"difference-{page}.png")
    x, y, x1, y1 = box
    rect = (max(0, x - 12), max(0, y - 12),
            min(left.width, x1 + 12), min(left.height, y1 + 12))
    w, h = rect[2] - rect[0], rect[3] - rect[1]
    detail = Image.new("RGB", (w * 3, h))
    for i, image in enumerate((left, right, diff)):
        detail.paste(image.crop(rect), (i * w, 0))
    detail.resize((w * 6, h * 2), Image.Resampling.NEAREST).save(dest / f"detail-{page}.png")
    return list(box)


def differences(base, candidate, dest):
    original, old, old_fonts = base
    current, new, new_fonts = candidate
    changes = {}
    global_changes = []
    if old_fonts != new_fonts:
        global_changes.append("font inputs")
    if original["title"] != current["title"]:
        global_changes.append("document title")
    n = max(len(old), len(new))
    if len(old) != len(new):
        global_changes.append("page count")
    spreads = set()
    for i in range(n):
        page = i + 1
        if i >= min(len(old), len(new)):
            changes[str(page)] = {"presence": "added" if i >= len(old) else "removed"}
        else:
            prev, now = original["pages"][i], current["pages"][i]
            changed = {k: True for k in prev if prev[k] != now[k]}
            pixels = pixel_diff(old[i], new[i], dest, page)
            if pixels:
                changed["pixels"] = pixels
            if changed:
                changes[str(page)] = changed
        if str(page) in changes and 1 < page and page - page % 2 < n:
            left = page - page % 2
            spreads.add(f"{left:02}-{left+1:02}")
    return dict(global_changes=global_changes, changed_pages=changes, spreads=sorted(spreads),
                equivalent=not changes and not global_changes)


def compare(args):
    packages()
    check_issue(args.issue)
    raster = shutil.which("pdftoppm")
    require(raster, "Install Poppler pdftoppm for an independent PDF comparison")
    binary, version = compiler()
    base = git("rev-parse", "--verify", "--end-of-options", args.base + "^{commit}")
    head = git("rev-parse", "--verify", "HEAD")
    require(base and head, "Comparison requires a resolvable Git base and HEAD")
    # Render both trees with the candidate's actual proof label and clock.
    dirty = bool(git("status", "--porcelain"))
    label = head[:12] + (" + edits" if dirty else "")
    epoch = int(os.environ.get("SOURCE_DATE_EPOCH") or git("show", "-s", "--format=%ct", "HEAD"))
    out = confined(Path("build") / args.issue / "comparison" / uuid.uuid4().hex, "build")
    out.mkdir(parents=True)
    out = out.resolve()
    with TemporaryDirectory() as tmp:
        root = Path(tmp).resolve()
        extract_base(base, root)
        with chdir(root):
            fetch(args.issue, cache=ROOT, historical=True, offline=getattr(args, "offline", False))
        before = prepare_pdf(root, binary, version, args.issue, out / "base", label, epoch, historical=True)
        after = prepare_pdf(ROOT, binary, version, args.issue, out / "candidate", label, epoch)
        prior, current = rasterize_pair(raster, before, after, args.jobs)
        result = differences(prior, current, out)
    result.update(schema_version=1, purpose="comparison-only", issue=args.issue, base=base,
                  tested=head, head=os.getenv("BLIT_HEAD_SHA") or head,
                  dirty=dirty, label=label, epoch=epoch, compiler=digest(binary),
                  raster=digest(raster), ppi=120,
                  pdf_sha256={"base": digest(before[0]), "candidate": digest(after[0])},
                  images={name: [digest(p) for p in value[1]]
                          for name, value in (("base", prior), ("candidate", current))})
    path = out / "report.json"
    write_json(path, result)
    receipt = dict(message=f"Equivalent: {result['equivalent']}. Report: {path}",
                   report=path.relative_to(ROOT).as_posix(), sha256=digest(path),
                   exit_code=0 if result["equivalent"] else 4, **result)
    if getattr(args, "review", False):
        from visual_review import review
        return review(receipt, prior, current, read_json(ROOT / "issues" / args.issue / "issue.json"))
    return receipt


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--base", required=True)
    p.add_argument("--offline", action="store_true", help="Restore the base only from pinned local inputs")
    p.add_argument("--review", action="store_true",
                   help="Write facing-page overviews and review.json. With --json return compact evidence.")
    p.add_argument("--jobs", type=int, choices=(1, 2), default=2 if (os.cpu_count() or 1) > 1 else 1,
                   help="Poppler processes for the two PDFs. Use 1 for serial conversion.")
    cli(p, compare)
