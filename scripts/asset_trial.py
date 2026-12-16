# SPDX-License-Identifier: MIT
"""Create and restore two isolated 998 proofs. This tool cannot publish anything."""
from contextlib import chdir
from pathlib import Path
import os
import shutil
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
import uuid
import zlib

from archive_assets import archive
from common import ROOT, cli, compiler, confined, digest, packages, parser, read_json, write_json
from fetch_assets import fetch
from prepare_assets import import_release, prepare, validate_stage
from structure import require

NUMBER = "998"
VERSIONS = ("1.0.0", "1.0.1")
BASE = Path("build/998")
SOURCE = Path("issues/998")


def target(path, index, patch):
    """Original raster targets with stable PNG bytes across operating systems."""
    palette = ("241C32", "4D3688", "9875D7", "E0C9E7", "FFE367", "FAF9FC")
    if index:
        palette = ("122C41", "166683", "1AA899", "6BE1C8", "FF937B", "FAF9FC")
    colors = [bytes.fromhex(c) for c in palette]
    scanlines = []
    for y in range(15):
        line = [b"\0"]
        for x in range(28):
            if index:
                n = ((x-14)**2 + (y-7)**2 + 4*patch) // 8
            else:
                n = (x // 4 + y // 3) if y < 12 else (x+y) % 2 * 5
            line.append(colors[n % len(colors)] * 32)
        scanlines.extend([b"".join(line)] * 32)
    data = b"".join(scanlines)
    # Standard uncompressed DEFLATE blocks avoid encoder-version differences.
    raw = bytearray(b"\x78\x01")
    for start in range(0, len(data), 65535):
        block = data[start:start+65535]
        raw += struct.pack("<BHH", start+len(block) == len(data), len(block), 65535-len(block))
        raw += block
    raw += struct.pack(">I", zlib.adler32(data))

    def chunk(kind, payload):
        return struct.pack(">I", len(payload)) + kind + payload + struct.pack(">I", zlib.crc32(kind+payload))

    header = struct.pack(">2I5B", 896, 480, 8, 2, 0, 0, 0)
    path.write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR", header)+chunk(b"IDAT", raw)+chunk(b"IEND", b""))


def stage_pair():
    previous = None
    paths = []
    for patch, version in enumerate(VERSIONS):
        tag = f"issue-998-assets-v{version}"
        folder = BASE / "asset-batches" / tag
        if not folder.exists():
            with TemporaryDirectory() as tmp:
                src = Path(tmp)
                rows = []
                for i, key in enumerate(("steps", "rings")):
                    target(src / (key+".png"), i, patch)
                    rows.append(dict(id=key, file=key+".png", section="demo", used_in=["demo"],
                                     creator="Blit", title=f"Synthetic test pattern / {key}",
                                     credit_text="Blit", license="CC-BY-4.0", accessed="2026-12-16",
                                     license_url="https://creativecommons.org/licenses/by/4.0/",
                                     modifications="Original programmatic calibration pattern",
                                     rights_status="cleared", repository_and_pdf=True))
                write_json(src / "batch.json", dict(schema_version=1, assets=rows))
                prepare(NUMBER, version, src, previous)
        files = validate_stage(NUMBER, tag, folder)
        require(len(files) == 3-patch, f"Invalid 998 delta: {tag}")
        previous = folder / "credits.json"
        paths.append(folder.resolve())
    old, new = [read_json(p / "credits.json")["assets"] for p in paths]
    require(old[0] == new[0] and old[1]["sha256"] != new[1]["sha256"], "Expected only rings to change")
    return paths


def sources(root):
    for name in ("scripts", "templates", "fonts"):
        shutil.copytree(ROOT / name, root / name, ignore=shutil.ignore_patterns("__pycache__"))
    for name in ("requirements.txt", ".typst-version"):
        shutil.copyfile(ROOT / name, root / name)
    folder = root / SOURCE
    (folder / "articles").mkdir(parents=True)
    write_json(folder / "issue.json", dict(schema_version=1, id=NUMBER, title="Blit asset trial 998",
               expected_pages=1, status="test", language="en", prototype_epoch=1797292800,
               authors=[dict(id="blit")], repository="https://github.com/retroSoC/blit",
               sources=[], articles=[dict(id="demo", title="Release calibration",
                                          file="articles/demo.typ", page=1, author="blit")]))
    (folder / "main.typ").write_text('#include "articles/demo.typ"\n', encoding="utf-8")
    shutil.copyfile(ROOT / "tests/fixtures/assets-998.typ", folder / "articles/demo.typ")


def render(root, destination, binary):
    env = dict(os.environ, TYPST=str(binary), PYTHONIOENCODING="utf-8",
               PYTHONPATH=os.pathsep.join(map(str, sys.path)))
    for script in ("build", "verify"):
        result = subprocess.run([sys.executable, "-B", f"scripts/{script}.py", NUMBER, "--json"],
                                env=env, cwd=root, capture_output=True, text=True, timeout=90)
        require(result.returncode == 0, f"Trial {script} failed: {result.stdout} {result.stderr}")
    out = root / BASE
    info = read_json(out / "build-info.json")
    require(info["pages"] == 1 and not info["warnings"], "Trial build has warnings or overflow")
    shutil.copytree(out, destination, ignore=shutil.ignore_patterns(".writer.lock"))
    return dict(pdf=info["pdf_sha256"], pixels=digest(out / "pages/page-1.png"))


def trial(args):
    packages()
    binary, _ = compiler()
    confined(BASE, "build").mkdir(exist_ok=True, parents=True)
    confined(BASE / "asset-batches", BASE)
    paths = stage_pair()
    mode = "public" if args.public else "local"
    out = confined(BASE / "trials" / uuid.uuid4().hex, BASE).resolve()
    out.mkdir(parents=True)
    report = dict(mode=mode, versions={}, message=f"Verified {mode} 998 trial under {out}", output=str(out))
    with TemporaryDirectory() as temp:
        work = Path(temp).resolve()
        backup = args.backup.resolve() if args.backup else work / "backup"
        require(not backup.exists() and not backup.is_relative_to(ROOT), "Choose a new independent backup")
        for version, folder in zip(VERSIONS, paths):
            source = folder / "credits.json"
            if args.public:
                source = Path(import_release(NUMBER, version)["output"]).resolve()
            credits = read_json(source)
            root = work / version
            sources(root)
            write_json(root / SOURCE / "credits.json", credits)
            with chdir(root):
                if not args.public:
                    for row in credits["assets"]:
                        dest = Path(row["path"])
                        dest.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copyfile(paths[0].parent / row["release_tag"] / "upload" / dest.name, dest)
                fetch(NUMBER, offline=not args.public)
                require(not fetch(NUMBER, offline=True)["fetched"], "Unexpected second transfer")
                receipt = archive(NUMBER, backup / version)
            source_manifest = folder / "upload/manifest.json"
            shutil.copyfile(source_manifest, backup / version / "manifest.json")
            require(digest(source_manifest) == digest(backup / version / "manifest.json"),
                    "Backup manifest does not match its staged source")
            result = render(root, out / version, binary)
            result.update(credits=receipt["credits_sha256"],
                          manifest=digest(backup / version / "manifest.json"))
            report["versions"][version] = result
        restored = work / "restore"
        sources(restored)
        # Use the trusted original credits, never trust the backup to choose its own pins.
        shutil.copyfile(paths[0] / "credits.json", restored / SOURCE / "credits.json")
        with chdir(restored):
            fetch(NUMBER, cache=backup / VERSIONS[0], offline=True)
        report["restored"] = render(restored, out / "restore", binary)
        first, second = report["versions"].values()
        require(report["restored"]["pixels"] == first["pixels"] != second["pixels"],
                "Unexpected rendered pattern after revision or restoration")
    write_json(out / "receipt.json", report)
    return report


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--public", action="store_true", help="Require published manifests and anonymous downloads")
    p.add_argument("--backup", type=Path, help="Keep a new archive outside both repositories")
    cli(p, trial)
