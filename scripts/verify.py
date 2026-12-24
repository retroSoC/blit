# SPDX-License-Identifier: MIT
"""Verify the selected proof, its current inputs, navigation and rendered outputs."""
import json
from pathlib import Path
import subprocess

from common import (cli, compiler, confined, digest, fonts, git, output_path,
                    packages, parser, read_json)
from pdfcheck import check_pdf
from structure import english, reconcile, records, require


def check_sources():
    if git("rev-parse", "--show-toplevel"):
        files = subprocess.check_output(
            ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"])
        files = [Path(p) for p in files.decode().split("\0") if p]
        for path in files:
            if path.parts[:1] == ("issues",) and "assets" in path.parts:
                require(not {"web", "first-party"}.intersection(path.parts)
                        and path.suffix.lower() not in (".jpg", ".jpeg"),
                        f"Keep downloaded photos and web inputs out of Git: {path}")
    else:
        files = [p for item in Path(".").iterdir()
                 if item.name not in {".git", ".local", ".cache", "build", "references", ".venv", ".tmp"}
                 for p in ([item] if item.is_file() else item.rglob("*"))]
    for path in files:
        english(path.as_posix(), "source path")
        if path.suffix not in {".typ", ".md", ".json", ".yml", ".yaml", ".py", ".v", ".sv",
                               ".csv", ".svg", ".txt", ".toml", ""} or not path.is_file():
            continue
        source = confined(path, ".").read_text(encoding="utf-8")
        english(source, path)
        if path.suffix == ".json":
            english(json.dumps(json.loads(source), ensure_ascii=False), path)


def names(number, count):
    width = len(str(count))
    return ([f"blit-{number}.pdf", "overview.png"] +
            [f"pages/page-{i:0{width}}.png" for i in range(1, count + 1)] +
            [f"spreads/{i:02}-{i+1:02}.png" for i in range(2, count, 2)])


def check_images(out, pages):
    from PIL import Image, ImageChops
    seen = set()
    for i, page in enumerate(pages, 1):
        name = f"pages/page-{i:0{len(str(len(pages)))}}.png"
        with Image.open(out / name) as file:
            image = file.convert("RGB")
        w, h = image.size
        require(all(abs(s * 120 / 72 - px) <= 1 for s, px in zip(page["size"], (w, h))),
                f"Wrong PNG dimensions on page {i}")
        require(any(low != high for low, high in image.getextrema()), f"Blank page {i}")
        fingerprint = digest(out / name)
        require(fingerprint not in seen, f"Duplicate page {i}")
        seen.add(fingerprint)
        if i == 1 or i == len(pages) and i % 2 == 0:
            continue
        if i % 2 == 0:
            with Image.open(out / f"spreads/{i:02}-{i+1:02}.png") as spread:
                require(spread.size == (2 * w, h), f"Incorrect spread for page {i}")
                expected = spread.crop((0, 0, w, h)).convert("RGB")
                right = spread.crop((w, 0, 2 * w, h)).convert("RGB")
        else:
            expected = right
        require(image.size == expected.size and ImageChops.difference(image, expected).getbbox() is None,
                f"Incorrect spread for page {i}")
    with Image.open(out / "overview.png") as overview:
        overview.verify()


def verify(number, out, private=False):
    versions = packages()
    edition = "private" if private else "public"
    issue, assets, required = records(number, edition)
    info = read_json(confined(out / "build-info.json", out))
    require(info["issue"] == number and info["edition"] == edition and info["draft"] is False,
            "Expected a strict proof of the selected edition")
    require(info["pages"] == info["expected_pages"] == issue["expected_pages"], "Stale page count")
    require(info["revision"] == git("rev-parse", "--verify", "HEAD"), "Proof revision is stale")
    require(info["typst_sha256"] == digest(compiler()[0]) and info["fonts"] == fonts(),
            "Compiler or fonts changed")
    require(info["pypdf"] == versions["pypdf"] and info["pillow"] == versions["Pillow"],
            "Python dependencies changed")
    require(info["assets"] == [a["id"] for a in assets], "Stale asset list")
    reconcile(number, required, info["inputs"])
    for path, sha in info["inputs"].items():
        require(digest(confined(path, ".")) == sha, f"Stale input: {path}")
    if issue["language"] == "en":
        check_sources()
    expected = set(names(number, info["pages"]))
    require(set(info["outputs"]) == expected, "Output manifest differs from expected public file set")
    for path in expected:
        file = confined(out / path, out)
        require(digest(file) == info["outputs"][path], f"Output changed: {path}")
    pdf = out / f"blit-{number}.pdf"
    require(digest(pdf) == info["pdf_sha256"], "Incorrect PDF digest")
    doc, warnings = check_pdf(pdf, issue)
    check_images(out, doc["pages"])
    return info, warnings + info["warnings"]


def main(args):
    out = output_path(args.issue, args.private_cover, args.out_dir)
    info, warnings = verify(args.issue, out, args.private_cover)
    result = f"Verified {info['edition']} issue {args.issue}: {info['pages']} pages, {len(warnings)} warnings"
    return dict(message="\n".join([result, *warnings]), output=str(out), warnings=warnings,
                sha256=info["pdf_sha256"], pages=info["pages"], visual_review="manual")


if __name__ == "__main__":
    cli(parser(__doc__, outputs=True), main)
