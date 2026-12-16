# SPDX-License-Identifier: MIT
"""Check the index or every introduced commit for publication asset violations."""
import hashlib
import json
from pathlib import PurePosixPath
import re
import subprocess

from asset_records import MIB, check_download, kind, require
from common import cli, parser

EXCEPTIONS = ".github/asset-size-exceptions.json"
FORBIDDEN = {".jpg", ".jpeg", ".jpe", ".heic", ".heif", ".avif", ".tif", ".tiff", ".webp",
             ".cr2", ".cr3", ".nef", ".arw", ".dng", ".raw", ".raf", ".psd", ".psb", ".xcf",
             ".blend", ".ai", ".pdf", ".zip", ".mp4", ".mov", ".gif", ".bmp"}
SOURCE = {".svg", ".typ", ".json", ".csv", ".py", ".v", ".sv"}
FONTS = {".ttf": b"\x00\x01\x00\x00", ".otf": b"OTTO"}
PNG = b"\x89PNG\r\n\x1a\n"
UPSTREAM = re.compile(r"(?:issues/[0-9]{3}|assets)/credits\.json")


def git(*args):
    return subprocess.check_output(["git", *args])


def resolve(rev):
    return git("rev-parse", "--verify", "--end-of-options", rev+"^{commit}").decode().strip()


def snapshot(rev, path):
    return git("cat-file", "blob", f"{rev}:{path}")


def exceptions(raw):
    doc = json.loads(raw)
    require(doc["schema_version"] == 1, "Unknown exception format")
    grants = set()
    for row in doc["exceptions"]:
        path = PurePosixPath(row["path"])
        require(not path.is_absolute() and ".." not in path.parts and row["reason"].strip()
                and row["reviewer"].strip() and row["approved"] is True
                and re.fullmatch(r"https://github\.com/retroSoC/blit/pull/[1-9][0-9]*(?:#[\w-]+)?",
                                 row["review_url"])
                and re.fullmatch("[a-f0-9]{64}", row["sha256"])
                and (path.suffix in SOURCE or (path.suffix in FONTS and path.parts[0] == "fonts")),
                f"Invalid or unreviewed size exception: {path}")
        grants.add((str(path), row["sha256"]))
    return grants


def forbidden_path(path):
    name = PurePosixPath(path.lower())
    return (name.suffix in FORBIDDEN or bool({"web", "first-party"} & set(name.parts))
            or name.parts[:2] == ("references", "private")
            or name.parts[0] in ("build", "dist", ".local"))


def check_credits(path, data):
    doc = json.loads(data)
    number = path.split("/")[1] if path.startswith("issues/") else None
    for row in doc["assets"]:
        mode = kind(row)
        if mode == "private":
            continue
        if mode in ("web", "release"):
            require(number is not None, "Keep download pins in issue credits")
            check_download(number, row)
            require(row.get("accessed") and row.get("license") and row.get("creator")
                    and row.get("credit_text") and row.get("used_in") and row.get("modifications"),
                    f"Missing public rights or attribution: {row['id']}")
        else:
            require(not row.get("source_url") and not forbidden_path(row["path"])
                    and row.get("ownership", "first-party") == "first-party"
                    and row.get("storage", "git") == "git",
                    f"External credits require a download record: {row['id']}")
    return doc["assets"]


def check_file(path, oid, rev, grants):
    name = PurePosixPath(path)
    ext = name.suffix.lower()
    require(not forbidden_path(path), "Cache, photo, master or publication output")
    size = int(git("cat-file", "-s", oid))
    if size > MIB:
        require(any(p == path for p, _ in grants), "Over 1 MiB without a pre-approved size exception")
    raw = git("cat-file", "blob", oid)
    sha = hashlib.sha256(raw).hexdigest()
    if size > MIB:
        require((path, sha) in grants, "File differs from the reviewed size exception")
    if raw.startswith(PNG) or ext == ".png":
        require(ext == ".png" and raw.startswith(PNG) and size <= MIB, "Unexpected raster bytes")
        require(re.fullmatch(r"issues/[0-9]{3}/assets/.+\.png", path) or path.startswith("assets/"),
                "Place original PNGs under registered asset paths")
        manifest = "/".join(name.parts[:2]) + "/credits.json" if path.startswith("issues/") else "assets/credits.json"
        rows = check_credits(manifest, snapshot(rev, manifest))
        require(any(a["path"] == path and kind(a) == "original" and a.get("sha256") == sha
                    and a.get("rights_status") == "cleared" and a.get("creator") for a in rows),
                "Register an original lightweight PNG with a matching SHA-256")
    elif ext in FONTS:
        require(name.parts[0] == "fonts" and raw.startswith(FONTS[ext]), "Mislabeled font")
        fonts = json.loads(snapshot(rev, "fonts/manifest.json"))["fonts"]
        require(any(f["path"] == path and f["sha256"] == sha for f in fonts), "Unpinned font")
    else:
        require(not raw.startswith((b"%PDF-", b"8BPS", b"BLENDER", b"GIF8", b"RIFF", b"PK\x03\x04",
                                    b"\xff\xd8\xff", b"II*\0", b"MM\0*")) and b"\0" not in raw,
                "Disguised or unsupported binary")
        raw.decode("utf-8")
        if ext in {".typ", ".svg", ".md", ".json", ".html"}:
            require(not re.search(br"data:image/[^,]{1,128};base64,", raw, flags=re.I),
                    "Do not embed a raster copy in source")
        if UPSTREAM.fullmatch(path):
            check_credits(path, raw)
        if path == EXCEPTIONS:
            exceptions(raw)


def changes(rev):
    args = ["--raw", "--no-abbrev", "--no-renames", "--diff-filter=ACMT", "-z"]
    if rev:
        parents = git("rev-list", "--parents", "-n", "1", rev).decode().split()[1:]
        raw = (git("diff", *args, parents[0], rev) if parents else
               git("diff-tree", "--root", "--no-commit-id", "-r", *args, rev))
    else:
        raw = git("diff", "--cached", *args)
    fields = raw.split(b"\0")[:-1]
    for header, path in zip(fields[::2], fields[1::2], strict=True):
        _, mode, _, oid, _ = header.decode().split()
        yield path.decode(), mode, oid


def check(base=None):
    if base:
        trusted = resolve(base)
        revisions = git("rev-list", "--reverse", trusted+"..HEAD").decode().splitlines()
    else:
        head = subprocess.run(["git", "rev-parse", "--verify", "--quiet", "HEAD"], capture_output=True)
        trusted = head.stdout.decode().strip()
        revisions = [""]
    grants = set()
    if trusted and git("ls-tree", "--name-only", trusted, "--", EXCEPTIONS):
        grants = exceptions(snapshot(trusted, EXCEPTIONS))
    count = 0
    for rev in revisions:
        files = list(changes(rev))
        for path, mode, oid in files:
            try:
                require(mode in ("100644", "100755"), "Links and submodules are not asset inputs")
                require(path != EXCEPTIONS or len(files) == 1, "Review the exception register separately")
                check_file(path, oid, rev, grants)
            except (ValueError, KeyError, TypeError, subprocess.CalledProcessError) as error:
                raise ValueError(f"{rev[:12] or 'index'} {path}: {error}") from error
            count += 1
    return dict(message=f"Checked {count} paths across {len(revisions)} snapshots.",
                files=count, snapshots=len(revisions))


if __name__ == "__main__":
    options = parser(__doc__, issue=False)
    mode = options.add_mutually_exclusive_group(required=True)
    mode.add_argument("--base", help="Check all commits after this trusted base")
    mode.add_argument("--staged", action="store_true", help="Inspect the Git index")
    cli(options, lambda args: check(args.base))
