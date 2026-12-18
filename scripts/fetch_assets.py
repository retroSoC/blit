# SPDX-License-Identifier: MIT
"""Verify registered public inputs and fetch missing files by their exact pins."""
from contextlib import closing
import hashlib
from http.client import HTTPException
import os
from pathlib import Path
from tempfile import NamedTemporaryFile
import time
import urllib.request
from urllib.parse import urlsplit

from asset_records import CDN, RELEASES, WEB_LIMIT, check_download, kind, origin, require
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
    return (path.is_file() and not path.is_symlink()
            and (path.stat().st_size == asset["size_bytes"] if kind(asset) == "release"
                 else path.stat().st_size <= WEB_LIMIT)
            and digest(path) == asset["sha256"])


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
        require(size == asset.get("size_bytes", size) and sha.hexdigest() == asset["sha256"],
                f"Unexpected web file for {asset['id']}. Check the size, source and rights.")
        if path.suffix == ".svg":
            from svg_asset import inspect_svg
            inspect_svg(temp.name)
        # Link a complete file without replacing a concurrent writer's edits.
        try:
            os.link(temp.name, path)
        except FileExistsError:
            require(valid(path, asset), f"Another process changed {path}")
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
                try:
                    with closing(download(asset["download_url"])) as stream:
                        install(stream, path, asset, limit)
                    break
                except (OSError, HTTPException) as error:
                    if attempt == 2:
                        raise ValueError(f"Cannot fetch {name} from {asset['download_url']}: "
                                         f"{type(error).__name__}") from error
                    time.sleep(2 ** attempt)
        fetched.append(name)
    return dict(fetched=fetched, cached=reused,
                message=f"Verified {len(queue)} public downloads, {len(reused)} cached.")


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--offline", action="store_true", help="Never access the network")
    p.add_argument("--check", action="store_true", help="Check local files without writes or network")
    p.add_argument("--cache", type=Path, help="Restore pinned inputs from a local archive root")
    cli(p, lambda a: fetch(a.issue, offline=a.offline, check=a.check, cache=a.cache))
