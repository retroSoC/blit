# SPDX-License-Identifier: MIT
"""Check reviewed exports, stage a delta or upload an explicitly requested draft."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
from urllib.error import HTTPError
from urllib.parse import urlsplit

from asset_records import (FIRST_LIMIT, IMAGE, MIB, RELEASES, REPO, SLUG, check_download,
                           kind, require, tag_for)
from common import check_issue, cli, confined, digest, parser, read_json, write_json
from structure import english, index
from fetch_assets import download

PUBLIC = ("id", "title", "creator", "credit_text", "license", "license_url",
          "modifications", "accessed")
RIGHTS = ("creator", "license", "license_url")
EXPORT = {"file", "section", "used_in", "rights_status", "repository_and_pdf", *PUBLIC}


def inspect_image(path):
    from PIL import Image
    require(path.is_file() and path.resolve() == path.absolute() and re.fullmatch(IMAGE, path.name),
            "Use a flat, lowercase JPEG, PNG or SVG filename without links")
    if path.suffix == ".svg":
        from svg_asset import inspect_svg
        return inspect_svg(path)
    size = path.stat().st_size
    require(0 < size <= FIRST_LIMIT, f"Invalid file size: {path.name}")
    with Image.open(path) as image:
        expected = "PNG" if path.suffix == ".png" else "JPEG"
        require(image.format == expected, f"Wrong image format: {path.name}")
        require(image.width * image.height <= 64_000_000
                and not getattr(image, "is_animated", False) and getattr(image, "n_frames", 1) == 1,
                "Supply a single frame of at most 64 megapixels")
        width, height = image.size
        image.verify()
    with Image.open(path) as image:
        image.load()
        # Reject metadata containers rather than guessing which camera fields are safe.
        allowed = {"jfif", "jfif_version", "jfif_unit", "jfif_density", "dpi",
                   "progressive", "progression", "transparency", "gamma", "srgb", "chromaticity"}
        require(not (set(image.info) - allowed) and not image.getexif()
                and not getattr(image, "private_chunks", [])
                and all(k == "APP0" for k, _ in getattr(image, "applist", [])),
                f"Export a metadata-free copy: {path.name} (check GPS, EXIF, XMP and comments)")
    return dict(size_bytes=size, sha256=digest(path), width=width, height=height)


def validate_public(item):
    for key in PUBLIC:
        value = item[key]
        require(isinstance(value, str) and value.strip() and len(value) <= 512
                and value.isprintable() and not value.startswith(("<", "file:")),
                f"Check public field {key}")
        english(value, key)
    uri = urlsplit(item["license_url"])
    require(uri.scheme == "https" and uri.hostname and not uri.username
            and not uri.password and not uri.query, "Use a public HTTPS license URL")


def inspect_batch(folder):
    batch = read_json(folder / "batch.json")
    rows = batch["assets"]
    require(batch.get("schema_version") == 1 and rows, "Expected a nonempty v1 batch")
    index(rows, "batch")
    files, hashes = set(), set()
    for row in rows:
        require(set(row) == EXPORT and row["rights_status"] == "cleared"
                and row["repository_and_pdf"] is True, "Expected only cleared public export fields")
        validate_public(row)
        require(re.fullmatch(SLUG, row["section"]) and re.fullmatch(SLUG, row["id"])
                and re.fullmatch(IMAGE, row["file"]) and row["file"] not in files,
                "Check asset ID, section and unique flat filename")
        files.add(row["file"])
        row.update(inspect_image(folder / row["file"]))
        require(row["sha256"] not in hashes, "Reuse one asset ID across multiple use sites")
        hashes.add(row["sha256"])
    return rows


def release_entry(number, tag, row):
    # A changed export gets a new cache name. Old copies remain usable offline.
    name = f"{row['id'][:55]}-{row['sha256'][:16]}{Path(row['file']).suffix}"
    entry = {k: v for k, v in row.items() if k not in ("file", "section", "width", "height")}
    entry.update(ownership="first-party", storage="github-release", release_tag=tag,
                 source_url=f"{RELEASES}/tag/{tag}", download_url=f"{RELEASES}/download/{tag}/{name}",
                 path=f"issues/{number}/assets/{row['section']}/first-party/{name}")
    check_download(number, entry)
    return entry


def previous_records(number, previous):
    auto = check_issue(number) / "credits.json"
    if previous is None and not auto.exists():
        return {}
    credits = read_json(previous or auto)
    require(credits["schema_version"] == 1, "Expected v1 credits")
    index(credits["assets"], "prior credit")
    for row in credits["assets"]:
        if kind(row) == "release":
            check_download(number, row)
    return {r["id"]: r for r in credits["assets"]}


def public_manifest_row(entry, width, height):
    # Do not disclose unpublished article IDs, cache paths or editorial work orders.
    return {**{k: entry[k] for k in PUBLIC}, "filename": Path(entry["path"]).name,
            "size_bytes": entry["size_bytes"], "sha256": entry["sha256"],
            "width": width, "height": height}


def prepare(number, version, folder, previous=None):
    tag = tag_for(number, version)
    rows = inspect_batch(folder)
    prior = previous_records(number, previous)
    old = {k: a for k, a in prior.items() if kind(a) == "release"}
    versions = [tuple(map(int, r["release_tag"].rsplit("-v", 1)[1].split("."))) for r in old.values()]
    if versions:
        major, minor, patch = max(versions)
        require(version == f"{major}.{minor}.{patch+1}", "Increment PATCH from the latest pinned batch")
    else:
        require(version == "1.0.0", "First batch must be 1.0.0")
    dest = confined(Path("build") / number / "asset-batches" / tag, Path("build") / number)
    require(not dest.exists(), "Preserve the existing batch. Verify it or move it aside.")
    dest.parent.mkdir(parents=True, exist_ok=True)
    delta, reused = [], []
    with TemporaryDirectory(dir=dest.parent) as scratch:
        stage = Path(scratch) / "batch"
        upload = stage / "upload"
        upload.mkdir(parents=True)
        for row in rows:
            key = row["id"]
            require(key not in prior or key in old, f"Asset ID already in use: {key}")
            entry = release_entry(number, tag, row)
            same = next((a for a in old.values() if a["sha256"] == row["sha256"]), None)
            if same:
                require(same["id"] == key and all(same[f] == entry[f] for f in RIGHTS),
                        "Reuse the original asset ID and license for identical bytes")
                prior[key] = {**same, "used_in": entry["used_in"]}
                reused.append(key)
                continue
            public = public_manifest_row(entry, row["width"], row["height"])
            target = upload / public["filename"]
            require(not target.exists(), "Filename collision")
            shutil.copyfile(folder / row["file"], target)
            require(digest(target) == entry["sha256"], "Source changed during staging")
            prior[key] = entry
            delta.append(public)
        if not delta:
            return dict(message="No changed files. No draft needed.", reused=reused, changed=[])
        write_json(upload / "manifest.json", dict(schema_version=1, issue=number, tag=tag, assets=delta))
        require((upload / "manifest.json").stat().st_size <= MIB, "Split this batch into smaller manifests")
        write_json(stage / "credits.json", dict(schema_version=1, assets=list(prior.values())))
        # Copy so Windows inherits the destination ACL instead of the private temp ACL.
        shutil.copytree(stage, dest, copy_function=shutil.copyfile)
    return dict(message=f"Review {dest}. No upload performed.", directory=dest.as_posix(),
                changed=[row["id"] for row in delta], reused=reused,
                manifest_sha256=digest(dest / "upload/manifest.json"))


def validate_stage(number, tag, stage):
    folder = stage / "upload"
    entries = previous_records(number, stage / "credits.json")
    expected, files = [], []
    for row in entries.values():
        if row.get("release_tag") != tag:
            continue
        validate_public(row)
        path = folder / Path(row["path"]).name
        info = inspect_image(path)
        require(info["sha256"] == row["sha256"] and info["size_bytes"] == row["size_bytes"],
                f"Staged export changed: {path.name}")
        files.append(path)
        expected.append(public_manifest_row(row, info["width"], info["height"]))
    manifest = folder / "manifest.json"
    files.append(manifest)
    require(expected and set(folder.iterdir()) == set(files)
            and manifest.resolve() == manifest.absolute(), "Unexpected or missing draft files")
    # Require exact canonical bytes, including no duplicate keys or hidden extra data.
    expected_bytes = (json.dumps(dict(schema_version=1, issue=number, tag=tag, assets=expected),
                                 ensure_ascii=False, indent=2) + "\n").encode()
    require(manifest.read_bytes() == expected_bytes, "Staged manifest changed")
    return files


def gh(*args):
    return subprocess.check_output(["gh", *args], text=True, encoding="utf-8", timeout=300).strip()


def draft(number, version):
    require(not os.environ.get("CI") and not os.environ.get("GITHUB_ACTIONS"),
            "Draft uploads are restricted to an explicitly authorized local operator")
    tag = tag_for(number, version)
    stage = confined(Path("build") / number / "asset-batches" / tag, Path("build") / number)
    files = validate_stage(number, tag, stage)
    hashes = {p.name: "sha256:" + digest(p) for p in files}
    enabled = json.loads(gh("api", f"repos/{REPO}/immutable-releases"))
    require(enabled.get("enabled") is True, "Enable immutable releases before uploading")
    target = gh("api", f"repos/{REPO}/commits/main", "--jq", ".sha")
    require(re.fullmatch("[0-9a-f]{40}", target), "Missing release target")
    url = gh("release", "create", tag, "--repo", REPO, "--draft", "--target", target,
             "--latest=false", "--title", tag, "--notes",
             f"Reviewed publication exports for asset batch {tag}. See manifest.json for attribution.",
             *map(str, files))
    # Do not edit, publish, replace or delete a failed upload.
    state = json.loads(gh("release", "view", tag, "--repo", REPO, "--json", "isDraft,tagName,assets"))
    require(state["isDraft"] and state["tagName"] == tag
            and {a["name"]: a["digest"] for a in state["assets"]} == hashes,
            "Draft verification failed. Inspect the upload before publication.")
    return dict(message=f"Verified draft {tag}. Maintainer publication required.", url=url, files=hashes)


def import_release(number, version):
    """Bind an anonymously retrieved manifest to the exact local batch and use sites."""
    tag = tag_for(number, version)
    stage = confined(Path("build") / number / "asset-batches" / tag, Path("build") / number)
    validate_stage(number, tag, stage)
    try:
        with download(f"{RELEASES}/download/{tag}/manifest.json") as response:
            data = response.read(MIB + 1)
    except HTTPError as error:
        raise ValueError(f"Public manifest unavailable for {REPO} {tag} (HTTP {error.code})") from error
    require(len(data) <= MIB and data == (stage / "upload/manifest.json").read_bytes(),
            "Published manifest differs from the staged batch")
    credits = read_json(stage / "credits.json")
    changed = {a["id"]: a for a in json.loads(data)["assets"]}
    for entry in credits["assets"]:
        if entry["id"] in changed:
            uploaded = changed[entry["id"]]
            for key in (*PUBLIC, "size_bytes", "sha256"):
                entry[key] = uploaded[key]
            entry["download_url"] = f"{RELEASES}/download/{tag}/{uploaded['filename']}"
            check_download(number, entry)
    output = stage / "import.json"
    write_json(output, credits)
    return dict(message=f"Review {output} before applying the issue credits.", output=output.as_posix())


def run(args):
    check_issue(args.issue)
    if args.action in ("draft", "import"):
        require(args.version and not args.input and not args.previous, "Supply only --issue and --version")
        action = draft if args.action == "draft" else import_release
        return action(args.issue, args.version)
    require(args.input and args.input.is_dir(), "Supply --input with batch.json and approved exports")
    if args.action == "check":
        rows = inspect_batch(args.input)
        for row in rows:
            release_entry(args.issue, tag_for(args.issue, "1.0.0"), row)
        large = [r["id"] for r in rows if r["size_bytes"] > 10*MIB]
        return dict(message=f"Checked {len(rows)} exports. Consider optimizing: {large}",
                    files=len(rows), large=large)
    require(args.version, "Supply --version")
    return prepare(args.issue, args.version, args.input, args.previous)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("action", choices=("check", "prepare", "draft", "import"))
    p.add_argument("--issue", required=True)
    p.add_argument("--version")
    p.add_argument("--input", type=Path)
    p.add_argument("--previous", type=Path, help="Earlier complete credits, defaults to this issue")
    cli(p, run)
