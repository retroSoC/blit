# SPDX-License-Identifier: MIT
"""Fetch the public web inputs declared in an issue's credit records."""
import hashlib
import os
import re
from tempfile import NamedTemporaryFile
import time
import urllib.request
from urllib.parse import urlsplit

from common import check_issue, cli, confined, digest, parser, read_json
from structure import require


def download(url):
    parts = urlsplit(url)
    require(parts.scheme == "https" and parts.netloc in {
        "raw.githubusercontent.com", "upload.wikimedia.org"
    }, f"Unsupported public asset origin: {url}")
    request = urllib.request.Request(url, headers={
        "User-Agent": "BlitEdit/1.0 (https://github.com/retroSoC/blit)"
    })
    # All current URLs address the originals directly. Do not follow moved files.
    opener = urllib.request.build_opener(NoRedirect)
    for attempt in range(3):
        try:
            with opener.open(request, timeout=35) as response:
                return response.read(16 * 1024 * 1024 + 1)
        except OSError:
            if attempt == 2:
                raise
            time.sleep(2 ** attempt)


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def fetch(number, *, cache=None, offline=False):
    directory = check_issue(number)
    assets = read_json(confined(directory / "credits.json", directory))["assets"]
    fetched, reused = [], []
    for asset in assets:
        if "download_url" not in asset:
            continue
        name, sha = asset["id"], asset["sha256"]
        path = confined(asset["path"], directory / "assets")
        require(asset.get("edition", "public") == "public" and asset["rights_status"] == "cleared"
                and asset.get("repository_and_pdf") is True and asset.get("source_url")
                and re.fullmatch("[0-9a-f]{64}", sha)
                and path.parent.name == "web"
                and (path.suffix.lower() in (".jpg", ".jpeg", ".png")
                     or path == directory / "assets/spacemit/web/Apache-2.0.license"),
                f"Invalid public download record: {name}")
        if path.exists():
            require(digest(path) == sha, f"Checksum mismatch: {path}. Move it aside and fetch again.")
            reused.append(name)
            continue
        # A comparison archive can reuse the exact current bytes, never its scripts.
        local = cache / path if cache else None
        if local and local.is_file() and not local.is_symlink() and digest(local) == sha:
            data = local.read_bytes()
        else:
            require(not offline, f"Missing pinned cache for {name}. Run python scripts/fetch_assets.py {number}")
            try:
                data = download(asset["download_url"])
            except OSError as error:
                raise ValueError(f"Cannot fetch {name} from {asset['download_url']}: {error}") from error
        require(len(data) <= 16 * 1024 * 1024 and hashlib.sha256(data).hexdigest() == sha,
                f"Unexpected web file for {name}. Verify the source and rights before changing the pin.")
        path.parent.mkdir(parents=True, exist_ok=True)
        with NamedTemporaryFile(dir=path.parent, suffix=".tmp", delete=False) as temp:
            temp.write(data)
        try:
            os.replace(temp.name, path)
        finally:
            if os.path.exists(temp.name):
                os.unlink(temp.name)
        fetched.append(name)
    return dict(fetched=fetched, cached=reused,
                message=f"Verified {len(fetched) + len(reused)} public downloads, {len(reused)} cached.")


if __name__ == "__main__":
    cli(parser(__doc__), lambda args: fetch(args.issue))
