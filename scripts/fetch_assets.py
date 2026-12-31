# SPDX-License-Identifier: MIT
"""Verify registered public inputs and fetch missing files by their exact pins."""
import base64
from contextlib import closing
import hashlib
from http.client import HTTPException
from io import BytesIO
import os
import struct
import zlib
from pathlib import Path
from tempfile import NamedTemporaryFile
import time
from urllib.error import HTTPError
import urllib.request
from urllib.parse import urlsplit

from asset_records import (CDN, ISHI_DIGEST, ISHI_SLIDES, OPENHW_SLIDES, RELEASES, WEB_LIMIT,
                           check_download, kind, matches_pin, origin, photo_windows, require)
from common import check_issue, cli, confined, digest, parser, read_json
from structure import index


class AssetRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        dest = urlsplit(newurl)
        if (req.full_url.startswith(RELEASES + "/download/") and code in (301, 302, 303, 307, 308)
                and dest.scheme == "https" and dest.netloc == CDN and not dest.fragment):
            # Never forward headers or credentials across hosts. No second redirect.
            return urllib.request.Request(newurl)
        raise ValueError("Unexpected asset redirect")


def download(url):
    if not url.startswith(RELEASES + "/download/"):
        origin(url)
    request = urllib.request.Request(url, headers={
        "User-Agent": "BlitEdit/1.0 (https://github.com/retroSoC/blit)"
    })
    return urllib.request.build_opener(AssetRedirect).open(request, timeout=35)


def valid(path, asset):
    if not path.is_file() or path.is_symlink():
        return False
    size = path.stat().st_size
    if "size_bytes" not in asset and size > WEB_LIMIT:
        return False
    if "size_bytes" in asset and size not in (asset["size_bytes"], asset.get("alternate_jpeg", {}).get("size_bytes")):
        return False
    return matches_pin(asset, size, digest(path))


def diagram_png(image):
    """Use the original RGBA samples, filter 0 and one IDAT on both OSes.

    Pillow wheels can link different zlib implementations. Their default
    re-encodings disagree at the byte level even for identical PDF pixels.
    """
    def chunk(tag, payload):
        return struct.pack(">I", len(payload)) + tag + payload + struct.pack(">I", zlib.crc32(tag + payload))

    rgba = image.convert("RGBA")
    pixels = rgba.tobytes()
    width = rgba.width * 4
    rows = b"".join(b"\0" + pixels[i:i + width] for i in range(0, len(pixels), width))
    header = struct.pack(">IIBBBBB", rgba.width, rgba.height, 8, 6, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(rows, level=6)) + chunk(b"IEND", b""))


def brief_figure(stream, asset):
    """Read only the reviewed XObject from the pinned PDF, never cache the brief."""
    from pypdf import PdfReader
    from pypdf.errors import PdfReadError

    spec = asset["extract"]
    raw = stream.read(WEB_LIMIT + 1)
    require(len(raw) <= WEB_LIMIT and hashlib.sha256(raw).hexdigest() == spec["pdf_sha256"],
            f"Unexpected source brief for {asset['id']}")
    try:
        pdf = PdfReader(BytesIO(raw), strict=True)
        total = spec["pages"] if asset.get("download_url") == OPENHW_SLIDES else 3
        require(len(pdf.pages) == total, "Unexpected source document length")
        page = pdf.pages[spec["page"] - 1]
        obj = page["/Resources"]["/XObject"][spec["object"]]
        require(obj["/Subtype"] == "/Image" and [obj["/Width"], obj["/Height"]] == asset["dimensions"],
                f"Wrong image in {asset['id']} brief")
        return BytesIO(diagram_png(page.images[spec["object"]].image))
    except (PdfReadError, KeyError, IndexError) as error:
        raise ValueError(f"Invalid document or image object for {asset['id']}") from error


def tour_figure(stream, asset):
    """Rebuild a fixed tour figure only after verifying its entire source."""
    from PIL import Image, ImageOps
    from pypdf import PdfReader

    spec = asset["tour_figure"]
    raw = stream.read(WEB_LIMIT + 1)
    require(len(raw) <= WEB_LIMIT and hashlib.sha256(raw).hexdigest() in spec["pins"],
            f"Changed source for {asset['id']}")
    method = spec["method"]
    if method == "pdf":
        pdf = PdfReader(BytesIO(raw), strict=True)
        page = pdf.pages[spec["page"] - 1]
        obj = page.images[spec["object"]]
        if asset["path"].endswith(".jpg"):
            return BytesIO(obj.data)
        return BytesIO(diagram_png(obj.image))
    if method == "openframe":
        raw = render_openframe(raw)
    with Image.open(BytesIO(raw)) as im:
        image = ImageOps.exif_transpose(im) if method == "orientation" else im
        require(list(image.size) == asset["dimensions"], "Unexpected image size")
        return BytesIO(diagram_png(image))


def render_openframe(raw):
    """Supply the missing viewport height from the reviewed SVG's viewBox."""
    from common import compiler
    from tempfile import TemporaryDirectory
    import subprocess

    binary, _ = compiler()
    with TemporaryDirectory() as directory:
        work = Path(directory)
        svg = raw.replace(b'width="1000">', b'width="1000" height="1436.3667599632366">', 1)
        (work / "grid.svg").write_bytes(svg)
        (work / "grid.typ").write_text(
            '#set page(width:90mm,height:auto,margin:0pt,fill:white)\n'
            '#image("grid.svg",width:90mm)\n', encoding="utf-8")
        subprocess.run([str(binary.resolve()), "compile", "--ignore-system-fonts",
                        "--font-path", str(Path("fonts").resolve()), "--ppi", "508",
                        "grid.typ", "grid.png"], cwd=work, check=True, timeout=60)
        return (work / "grid.png").read_bytes()


def read_slides(stream):
    """Verify the whole ISHI-KAI deck once before extracting its photographs."""
    from pypdf import PdfReader
    data = stream.read(WEB_LIMIT + 1)
    require(len(data) <= WEB_LIMIT and hashlib.sha256(data).hexdigest() == ISHI_DIGEST,
            "Unexpected ISHI-KAI slide deck")
    return PdfReader(BytesIO(data), strict=True)


def slide_photo(pdf, asset):
    spec = asset["extract"]
    page = pdf.pages[spec["page"] - 1]
    for ref in page["/Resources"]["/XObject"].values():
        if ref.idnum == spec["object"]:
            obj = ref.get_object()
            require(obj["/Subtype"] == "/Image" and obj["/Filter"] == "/DCTDecode"
                    and [obj["/Width"], obj["/Height"]] == asset["dimensions"],
                    "Wrong ISHI-KAI photo object")
            # Match the pinned editorial extraction, including pypdf's JPEG encoding.
            image = next(pic for pic in page.images if pic.indirect_reference == ref)
            return BytesIO(image.data)
    raise ValueError("Missing ISHI-KAI slide photograph")


def keep_complete(temp, path, asset):
    """Publish only a complete, verified file without replacing a concurrent edit."""
    try:
        os.link(temp, path)
    except FileExistsError:
        require(valid(path, asset), f"Another process changed {path}")


def make_window(photo, asset, view):
    """Clip the original bytes with an editorial path. No SVG is downloaded."""
    width, height = asset["dimensions"]
    w = view["basis"]
    h = w * height / width
    mime = "image/png" if photo.suffix == ".png" else "image/jpeg"
    x, y, dx, dy = view["box"]
    data = base64.b64encode(photo.read_bytes()).decode("ascii")
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
            f'width="{dx}" height="{dy}" viewBox="{x} {y} {dx} {dy}">\n'
            f'<defs><clipPath id="contour"><path d="{view["outline"]}" clip-rule="evenodd"/></clipPath></defs>\n'
            f'<g clip-path="url(#contour)"><image width="{w}" height="{h}" '
            f'xlink:href="data:{mime};base64,{data}"/></g></svg>').encode("ascii")


def prepare_windows(queue, directory, check):
    for photo, (asset, _) in queue.items():
        for target, view in photo_windows(asset):
            path = confined(target, directory / "assets")
            expected = make_window(photo, asset, view)
            require(hashlib.sha256(expected).hexdigest() == view["sha256"],
                    f"Photo window and pin disagree: {target}")
            if path.exists():
                require(valid(path, view), f"Checksum mismatch: {path}. Move it aside and fetch again.")
                continue
            require(not check, f"Missing photographic window: {path}")
            temp = NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False)
            try:
                with temp:
                    temp.write(expected)
                keep_complete(temp.name, path, view)
            finally:
                Path(temp.name).unlink(missing_ok=True)


def install(stream, path, asset, limit):
    size = 0
    sha = hashlib.sha256()
    temp = NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False)
    try:
        with temp:
            while chunk := stream.read(128 * 1024):
                size += len(chunk)
                require(size <= limit, f"File exceeds limit for {asset['id']}")
                sha.update(chunk)
                temp.write(chunk)
        require(matches_pin(asset, size, sha.hexdigest()),
                f"Unexpected web file for {asset['id']}. Check the size, source and rights.")
        if "dimensions" in asset:
            from PIL import Image
            with Image.open(temp.name) as picture:
                expected = {".webp": "WEBP", ".png": "PNG", ".jpg": "JPEG", ".jpeg": "JPEG"}[path.suffix]
                if asset["id"] in {"tour-ihpp-7", "tour-valparaiso", "tour-skyline-ihp"}:
                    expected = "MPO"  # Camera originals with a JPEG primary frame.
                require(picture.format == expected and list(picture.size) == asset["dimensions"],
                        f"Wrong image format or dimensions for {asset['id']}")
                picture.verify()
        if path.suffix == ".svg":
            from svg_asset import inspect_svg
            inspect_svg(temp.name)
        keep_complete(temp.name, path, asset)
    finally:
        Path(temp.name).unlink(missing_ok=True)


def fetch(number, *, cache=None, offline=False, check=False, historical=False):
    directory = check_issue(number)
    assets = read_json(confined(directory / "credits.json", directory))["assets"]
    index(assets, "asset")
    queue = {}
    fetched, reused = [], []
    for asset in assets:
        mode = kind(asset, historical=historical)
        if mode not in ("release", "web"):
            continue
        limit = check_download(number, asset)
        path = confined(asset["path"], directory / "assets")
        require(path not in queue, f"Duplicate asset path: {path}")
        queue[path] = (asset, limit)

    slides = None
    next_thumbnail = 0
    for path, (asset, limit) in queue.items():
        name = asset["id"]
        if path.exists():
            require(valid(path, asset), f"Checksum mismatch: {path}. Move it aside and fetch again.")
            if path.suffix == ".svg":
                from svg_asset import inspect_svg
                inspect_svg(path)
            reused.append(name)
            continue
        require(not check, f"Missing cached file: {path}")
        local = Path(cache) / path if cache else None
        if local and local.resolve() == local.absolute() and valid(local, asset):
            path.parent.mkdir(parents=True, exist_ok=True)
            with local.open("rb") as stream:
                install(stream, path, asset, limit)
        else:
            require(not offline, f"Missing pinned cache for {name}. Run python scripts/fetch_assets.py {number}")
            path.parent.mkdir(parents=True, exist_ok=True)
            for attempt in range(3):
                # Older tour editions can need several large Commons thumbnails
                # in succession when the candidate replaces every city photo.
                if historical and asset["download_url"].startswith("https://upload.wikimedia.org/wikipedia/commons/thumb/"):
                    wait = next_thumbnail - time.monotonic()
                    if wait > 0:
                        time.sleep(wait)
                    next_thumbnail = time.monotonic() + 22
                try:
                    if asset["download_url"] == ISHI_SLIDES:
                        if slides is None:
                            with closing(download(ISHI_SLIDES)) as stream:
                                slides = read_slides(stream)
                        install(slide_photo(slides, asset), path, asset, limit)
                    else:
                        with closing(download(asset["download_url"])) as stream:
                            if "tour_figure" in asset:
                                data = tour_figure(stream, asset)
                            else:
                                data = brief_figure(stream, asset) if "extract" in asset else stream
                            install(data, path, asset, limit)
                    break
                except ValueError as error:
                    raise ValueError(f"{name}: {error}") from error
                except (OSError, HTTPException) as error:
                    detail = type(error).__name__
                    delay = 2 ** attempt
                    if isinstance(error, HTTPError):
                        detail = f"HTTP {error.code}"
                        if error.code in (429, 503):
                            retry = (error.headers or {}).get("Retry-After", "")
                            delay = max(delay, int(retry) if retry.isdecimal() else 60)
                    if attempt == 2 or delay > 120:
                        raise ValueError(f"Cannot fetch {name} from {asset['download_url']}: "
                                         f"{detail}") from error
                    time.sleep(delay)
        fetched.append(name)
    prepare_windows(queue, directory, check)
    return dict(fetched=fetched, cached=reused,
                message=f"Verified {len(queue)} public downloads, {len(reused)} cached.")


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--offline", action="store_true", help="Never access the network")
    p.add_argument("--check", action="store_true", help="Check local files without writes or network")
    p.add_argument("--cache", type=Path, help="Restore pinned inputs from a local archive root")
    cli(p, lambda a: fetch(a.issue, offline=a.offline, check=a.check, cache=a.cache))
