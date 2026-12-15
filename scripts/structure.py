# SPDX-License-Identifier: MIT
"""Validate the v1 issue records and reconcile them with Typst's actual inputs."""
from pathlib import Path
import re
from urllib.parse import urlsplit

from common import check_issue, confined, digest, read_json


def require(condition, message):
    if not condition:
        raise ValueError(message)


def index(entries, kind):
    keys = [item["id"] for item in entries]
    require(all(isinstance(k, str) and k.strip() for k in keys)
            and len(set(keys)) == len(keys), f"Empty or duplicate {kind} ID")
    return set(keys)


def file(path, directory):
    checked = confined(path, directory)
    require(checked.is_file(), f"Missing input: {checked}")
    return checked.as_posix()


def records(number, edition):
    directory = check_issue(number)
    issue = read_json(file(directory / "issue.json", directory))
    credits = read_json(file(directory / "credits.json", directory))
    require(issue["schema_version"] == credits["schema_version"] == 1, "Unknown schema version")
    require(issue["id"] == number, "Directory and issue ID disagree")
    count = issue["expected_pages"]
    require(type(count) is int and count > 0, "Invalid expected page count")
    if number == "000":
        require(count == 8 and issue["language"] == "en", "Issue 000 requires eight English pages")
    articles = issue["articles"]
    ids = index(articles, "article")
    authors = index(issue["authors"], "author")
    index(issue["sources"], "source")
    index(credits["assets"], "asset")
    required = {".typst-version", "fonts/manifest.json"}
    require(articles and articles[0]["page"] == 1, "First article must start on the cover")
    for name in ("main.typ", "issue.json", "credits.json"):
        required.add(file(directory / name, directory))
    previous = 0
    for entry in articles:
        page = entry["page"]
        require(type(page) is int and previous < page <= count, f"Invalid start page: {entry['id']}")
        previous = page
        require(entry["author"] in authors, f"Unknown author: {entry['id']}")
        article = file(directory / entry["file"], directory / "articles")
        require(article not in required, f"Duplicate article file: {article}")
        required.add(article)
        if "example" in entry:
            for key in ("rtl", "testbench"):
                required.add(file(entry["example"][key], "examples"))
    for record in issue["sources"] + credits["assets"]:
        require(record["used_in"] and set(record["used_in"]) <= ids,
                f"Invalid article reference: {record['id']}")
    for source in issue["sources"]:
        url = urlsplit(source["url"])
        require(url.scheme in ("https", "http") and url.hostname, f"Invalid URL: {source['id']}")
    active = []
    for asset in credits["assets"]:
        scope = asset.get("edition")
        require(scope in (None, "public", "private"), "Unknown asset edition")
        if scope is not None and scope != edition:
            continue
        name = asset["id"]
        if scope == "private":
            require(asset["rights_status"] == "excluded" and asset.get("sha256"),
                    f"Missing private asset controls: {name}")
            directory_for_asset = Path("references/private") / number
        else:
            require(asset["rights_status"] == "cleared" and all(asset.get(key) for key in
                    ("creator", "license", "credit_text", "modifications")),
                    f"Unresolved public credit: {name}")
            directory_for_asset = directory / "assets"
        path = file(asset["path"], directory_for_asset)
        require(path not in required, f"Duplicate asset path: {path}")
        if "sha256" in asset:
            require(digest(path) == asset["sha256"], f"Asset checksum mismatch: {name}")
        required.add(path)
        active.append(asset)
    return issue, active, required


def reconcile(number, required, inputs, *, complete=True):
    for path in inputs:
        if path in required or path == f"issues/{number}/layout.typ":
            continue
        if path.startswith("templates/") and path.endswith(".typ"):
            continue
        raise ValueError(f"Undeclared input: {path}")
    missing = required.difference(inputs)
    require(not complete or not missing, f"Declared inputs absent from compilation: {sorted(missing)}")


HAN = re.compile(r"[\u2e80-\u2fff\u3000-\u303f\u3100-\u312f\u31a0-\u31bf\u31c0-\u31ef"
                 r"\u3400-\u4dbf\u4e00-\u9fff\uf900-\ufaff\ufe30-\ufe4f\uff01-\uff60"
                 r"\U00020000-\U0002fa1f\U00030000-\U0003347f]")


def english(text, origin):
    match = HAN.search(text)
    if match:
        raise ValueError(f"Unexpected U+{ord(match[0]):04X} in {origin}")
