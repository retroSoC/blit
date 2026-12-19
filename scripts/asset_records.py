# SPDX-License-Identifier: MIT
"""Publication file identities shared by fetching, preparation and validation."""
import re
from datetime import date
from pathlib import Path
from urllib.parse import urlsplit

REPO = "retroSoC/blit-assets"
RELEASES = f"https://github.com/{REPO}/releases"
WEB_HOSTS = {"raw.githubusercontent.com", "upload.wikimedia.org"}
# Permission covers individual resources, not arbitrary objects on shared CDNs.
PROFILE_MEDIA = {
    "https://cdn-resource.spacemit.com/file/officialweb/assets/images/products/productsummary/K3.webp":
        ("k3-render", "spacemit/web/k3.webp"),
    "https://cdn-resource.spacemit.com/file/chip/K3/K3_brief_en.pdf":
        ("k3-architecture", "spacemit/web/k3-architecture.png"),
    "https://cdn-resource.spacemit.com/file/officialweb/assets/images/products/productsummary/V100.webp":
        ("v100-render", "spacemit/web/v100.webp"),
    "https://cdn-resource.spacemit.com/file/chip/V100/v100_brief_en.pdf":
        ("v100-architecture", "spacemit/web/v100-architecture.png"),
    "https://occ-oss-prod.oss-cn-hangzhou.aliyuncs.com/userFiles/1355904/1774166425438/cc5505abab8bebeb763f0f743a61367a.jpg":
        ("c950-render", "xuantie/web/c950.jpg"),
    "https://occ-oss-prod.oss-cn-hangzhou.aliyuncs.com/userFiles/1355904/1774166625408/38d8d896f52ba2e0cd445db14c677e5b.png":
        ("c950-architecture", "xuantie/web/c950-architecture.png"),
}
# The university newspaper permits this credited photograph. Pin only that file.
USP_JPEG = "https://jornal.usp.br/wp-content/uploads/2026/12/20261207_00_placa_programacao_poodletoy_usp.jpg"
USP_PAGE = "https://jornal.usp.br/universidade/placa-de-programacao-desenvolvida-na-usp-com-tecnologia-nacional-pode-ter-aplicacao-industrial-e-educacional/"
USP_SHA = "c9a8fe8b2a5f8fe5f64b5c263d084ee83754ea56b43e269b99a3eee9d8399575"
# A single approved public portrait. A profile URL can return different
# bytes later, so the ordinary hash and no-redirect checks still apply.
EDITOR_PHOTO = "https://avatars.githubusercontent.com/u/13957314?v=4"
CDN = "release-assets.githubusercontent.com"
MIB = 1024 * 1024
FIRST_LIMIT = 64 * MIB
WEB_LIMIT = 16 * MIB
VERSION = r"(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)\.(?:0|[1-9]\d*)"
SLUG = r"[a-z0-9][a-z0-9_-]{0,79}"
IMAGE = SLUG + r"\.(?:jpg|jpeg|png|svg)"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def tag_for(number, version):
    require(re.fullmatch(r"[0-9]{3}", number) and re.fullmatch(VERSION, version),
            "Expected a three-digit issue and a numeric MAJOR.MINOR.PATCH")
    return f"issue-{number}-assets-v{version}"


def check_tag(number, tag):
    require(tag == tag_for(number, tag.rpartition("-v")[2]), "Release tag and issue disagree")


def kind(asset, *, historical=False):
    """Preserve v1 credits for bundled originals, private inputs and upstream files."""
    first = asset.get("ownership") == "first-party" or asset.get("storage") == "github-release"
    if first or "first-party" in Path(asset["path"]).parts or "release_tag" in asset:
        require(asset.get("ownership") == "first-party" and asset.get("storage") == "github-release",
                "Incomplete first-party release identity")
        return "release"
    if asset.get("edition") == "private":
        require("download_url" not in asset, "Private inputs cannot be downloaded")
        return "private"
    if "download_url" in asset or "web" in Path(asset["path"]).parts:
        require(asset.get("ownership", "third-party") == "third-party"
                and asset.get("storage", "web") == "web", "Invalid upstream ownership")
        return "web"
    require(historical or not asset.get("source_url"),
            "External material needs a pinned download")
    require(asset.get("ownership", "first-party") == "first-party"
            and asset.get("storage", "git") == "git", "Invalid original ownership")
    return "original"


def origin(url):
    parts = urlsplit(url)
    require(parts.scheme == "https" and not parts.fragment
            and (parts.netloc in WEB_HOSTS or url in PROFILE_MEDIA or url in (EDITOR_PHOTO, USP_JPEG)),
            f"Unsupported public asset origin: {url}")
    return parts


def photo_windows(asset):
    """Give each local clip a safe path beside its pinned photograph."""
    views = asset.get("views", {})
    require(isinstance(views, dict), "Expected named photo windows")
    if not views:
        return
    path = Path(asset["path"])
    require(kind(asset) == "web" and path.parent.name == "web" and
            path.suffix in (".png", ".jpg", ".jpeg") and "dimensions" in asset,
            "Only verified web photographs can have windows")
    for name, view in views.items():
        box = view.get("box")
        require(re.fullmatch(SLUG, name) and type(view.get("basis")) is int and view["basis"] > 0
                and isinstance(box, list) and len(box) == 4
                and all(type(v) in (float, int) and 0 <= v <= 16384 for v in box)
                and min(box[2:]) > 0 and re.fullmatch(r"[MmLlHhVvQqCcAaZz0-9eE., +\-]+", view.get("outline", ""))
                and re.fullmatch("[a-f0-9]{64}", view.get("sha256", "")),
                f"Invalid photographic window: {name}")
        yield path.with_name(f"view-{name}.svg"), view


def check_download(number, asset):
    """Check both permission and exact destination before any network or cache I/O."""
    mode = kind(asset)
    path = Path(asset["path"])
    name = asset["id"]
    require(mode in ("web", "release") and asset.get("edition", "public") == "public"
            and asset.get("rights_status") == "cleared"
            and asset.get("repository_and_pdf") is True and asset.get("source_url")
            and re.fullmatch("[0-9a-f]{64}", asset.get("sha256", ""))
            and len(path.parts) == 6 and path.parts[:3] == ("issues", number, "assets")
            and re.fullmatch(SLUG, path.parts[3])
            and asset["path"] == path.as_posix(), f"Invalid public download record: {name}")
    if mode == "web":
        url = asset["download_url"]
        origin(url)
        if name == "brief-usp" or url == USP_JPEG:
            require(name == "brief-usp" and url == USP_JPEG
                    and asset["path"] == f"issues/{number}/assets/briefs/web/poodle-toy.jpg"
                    and asset["source_url"] == USP_PAGE and asset["sha256"] == USP_SHA
                    and asset.get("dimensions") == [1200, 630] and asset.get("size_bytes") == 64655
                    and asset.get("credit_text") == "Daniela Gonçalves / USP Imagens / Jornal da USP"
                    and asset.get("permission", "").strip(), "Check the USP workshop photograph")
        if name == "editor-yuchi" or url == EDITOR_PHOTO:
            require(name == "editor-yuchi" and url == EDITOR_PHOTO
                    and asset["path"] == f"issues/{number}/assets/people/web/yuchi-miao.jpg"
                    and asset["source_url"] == "https://github.com/maksyuki"
                    and asset.get("credit_text") == "@maksyuki"
                    and asset.get("permission", "").strip() and asset.get("license")
                    and asset.get("dimensions") == [460, 460]
                    and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT,
                    "Check the approved editorial portrait")
        if "dimensions" in asset:
            require(len(asset["dimensions"]) == 2 and all(type(i) is int and 0 < i <= 8192
                    for i in asset["dimensions"]), f"Invalid image dimensions: {name}")
        if "views" in asset:
            list(photo_windows(asset))
        if url in PROFILE_MEDIA:
            require(PROFILE_MEDIA[url] == (name, "/".join(path.parts[3:]))
                    and asset.get("permission", "").strip() and asset.get("license")
                    and asset.get("credit_text") and asset.get("creator")
                    and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT
                    and len(asset.get("dimensions", [])) == 2
                    and all(type(i) is int and 0 < i <= 4096 for i in asset["dimensions"]),
                    f"Check the approved profile artwork and credit for {name}")
        else:
            require(name not in {item[0] for item in PROFILE_MEDIA.values()}
                    and path.parent.name == "web"
                    and (path.suffix.lower() in (".jpg", ".jpeg", ".png")
                         or path.as_posix() == f"issues/{number}/assets/spacemit/web/Apache-2.0.license"),
                    f"Invalid web input path: {name}")
        if url.endswith(".pdf") and url in PROFILE_MEDIA:
            spec = asset.get("extract")
            require(isinstance(spec, dict) and spec.get("page") == 3 and spec.get("object") == "/X1"
                    and re.fullmatch("[a-f0-9]{64}", spec.get("pdf_sha256", "")),
                    f"Expected a pinned English brief for {name}")
        else:
            require("extract" not in asset, f"Unsupported document extraction for {name}")
        return WEB_LIMIT

    tag = asset["release_tag"]
    check_tag(number, tag)
    require(path.parent.name == "first-party" and re.fullmatch(IMAGE, path.name)
            and re.fullmatch(SLUG, name)
            and asset["source_url"] == f"{RELEASES}/tag/{tag}"
            and asset.get("download_url") == f"{RELEASES}/download/{tag}/{path.name}",
            f"Expected an exact {REPO} release URL and filename for {name}")
    require(type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= FIRST_LIMIT,
            f"Invalid size for {name}, maximum 64 MiB")
    require(all(isinstance(asset.get(k), str) and asset[k].strip() for k in
                ("creator", "credit_text", "license", "title", "modifications", "accessed"))
            and isinstance(asset.get("license_url"), str)
            and urlsplit(asset["license_url"]).scheme == "https"
            and urlsplit(asset["license_url"]).hostname
            and asset.get("used_in") and isinstance(asset["used_in"], list)
            and all(isinstance(s, str) and s.strip() for s in asset["used_in"]),
            f"Incomplete release attribution: {name}")
    date.fromisoformat(asset["accessed"])
    return asset["size_bytes"]
