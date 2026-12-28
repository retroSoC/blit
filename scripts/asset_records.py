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
# World Tour media use exact source and filename pairs. Do not open up a whole host.
ISHI_SLIDES = "https://ishi-kai.org/assets/presentation/2026/ISHI-KAI_JP_2026.pdf"
ISHI_DIGEST = "797454f23dfc058542fcd166c368c2a89980b63be6a0a34d19304599753c039b"
ISHI_IMAGES = {16: {116}, 17: {120}, 35: {296, 297}, 38: {312, 314, 315}, 39: {319, 320}}
OPENHW_SLIDES = "https://open-src-soc.org/2021-03/media/slides/3rd-RISC-V-Meeting-2021-03-31-17h00-Rick-O%27Connor.pdf"
OPENHW_FIGURE = {"page": 12, "object": "/Im66", "pages": 22,
                  "pdf_sha256": "4a0c6120a87eb5cba44c9555a958e208d917a83ff59759dfff8de9738ecc3976"}
# Seven lowRISC JPEGs also have a losslessly optimised CDN encoding.
DUAL_JPEGS = frozenset(('lc-m2.jpg', 'lc-m3.jpg', 'ld-m2.jpg', 'ld-m3.jpg', 'lw-57.jpg', 'lw-84.jpg', 'lw-87.jpg'))
TOUR_FILES = {
    # The four-stop edition remains reproducible in historical comparisons.
    "asiasg-00.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/d/da/Aerial_view_of_the_Civic_District%2C_Singapore_River_and_Central_Business_District%2C_Singapore_-_20080518.jpg",
    "es-04.webp":
        "https://openecos.com/en/res/img/web/news/20261208/02.webp",
    "ez-19.webp":
        "https://openecos.com/en/res/img/web/news/20260227/16.webp",
    "gf1-i.jpg":
        "https://www.goodfreephotos.com/albums/switzerland/zurich/skyline-over-zurich-switzerland.jpg",
    "gf17-i.jpg":
        "https://www.goodfreephotos.com/albums/japan/tokyo/cityscape-view-of-tokyo-with-all-the-buildings-japan.jpg",
    "i24-03.png":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_OpenMPW_PTC06-1/0c9eec2799fbf4f19529e0bb261a8041a536de12/Submitted/all_members_layout_using.png",
    "idie-01.jpg":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_WaferSapce-GF180-1/ae2164f4467793373d5fd351330a96c95ceb744c/chip_photo/sample_die_01.jpg",
    "idie-03.jpg":
        "https://raw.githubusercontent.com/ishi-kai/ISHI-KAI_Multiple_Projects_WaferSapce-GF180-1/ae2164f4467793373d5fd351330a96c95ceb744c/chip_photo/File_158.JPG",
    "ifaire-02.jpg":
        "https://ishi-kai.org/assets/images/MFT2023/InverterPuzzle.jpg",
    "ifaire-03.jpg":
        "https://ishi-kai.org/assets/images/MFT2023/InverterPuzzle3D.jpg",
    "itbig-02.jpg":
        "https://www.ospn.jp/press/wp-content/uploads/2024/10/20241026_104239.jpeg",
    "p13-01.jpg":
        "https://asic.ethz.ch/2013/pulp_v1.jpg",
    "p13-06.jpg":
        "https://asic.ethz.ch/2013/pulp_die1.jpg",
    "pg-124.jpg":
        "https://pulp-platform.org/img/gallery/orconf/orconf_gapuino.jpg",
    "pg-14.jpg":
        "https://pulp-platform.org/img/gallery/efclsummer2024/luca.jpg",
    "pg-158.jpg":
        "https://pulp-platform.org/img/gallery/nips/gapuino.jpg",
    "pg-72.jpg":
        "https://pulp-platform.org/img/gallery/bologna/bolognaN1.jpg",
    "pg-84.jpg":
        "https://pulp-platform.org/img/gallery/hackathon/gal1.jpg",
    "pg-92.jpg":
        "https://pulp-platform.org/img/gallery/hackathon/gal5.jpg",
    "pimp-01.png":
        "https://pulp-platform.org/img/impl/IoTProc.png",
    "pimp-02.png":
        "https://pulp-platform.org/img/impl/cluster.png",
    "t1-01.png":
        "https://tinytapeout.com/images/whole_die.png",
    "t1-02.png":
        "https://tinytapeout.com/images/render.png",
    "t8-02.jpg":
        "https://tinytapeout.com/news/tt08-arrives/images/tt08.jpg",
    "t8-03.png":
        "https://tinytapeout.com/news/tt08-arrives/images/figure%20884.1.png",
    "tkit-02.jpg":
        "https://tinytapeout.com/news/tt-lending-library/images/fpga-kit.jpg",
    "tstart-01.jpg":
        "https://tinytapeout.com/news/tt02-silicon-bringup/images/Live.jpg",
    "tv-04.jpg":
        "https://fossi-foundation.org/blog/2025-09-21-orconf-2025-review/orconf-2025-groupphoto.jpg",
    "tw-01.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/matt.jpg",
    "tw-03.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/workshop.jpg",
    "tw-04.jpg":
        "https://tinytapeout.com/news/bsc-workshop/images/bcs.jpg",
    "va-09.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/1/1e/Ciutat_vella_vista.jpg",
    "w1-04.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/tim-wafer-box.jpg",
    "w1-05.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/wafer-first-look.jpg",
    "w1-07.jpg":
        "https://wafer.space/assets/images/news/run1-wafers-arrived/wafer-closeup.jpg",
    "wc-08.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-on-vacuum-chuck.jpg",
    "wc-12.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/wirebonder-operator.jpg",
    "wc-14.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-bonded-side-view.jpg",
    "wcoll-07.jpg":
        "https://wafer.space/assets/images/news/ws-tt-hackaday-collab-2026/mounted-breakout.jpg",
    "wcoll-13.jpg":
        "https://wafer.space/assets/images/news/ws-tt-hackaday-collab-2026/wirebond-done-close.jpg",
    "wh-13.jpg":
        "https://wafer.space/assets/images/products/gf180mcu-wafer-edge-1.jpg",
    "wki-07.png":
        "https://wafer.space/assets/images/news/kianv-riscv-soc/chip_top_white.png",
    "wolf-06.jpg":
        "https://asic.ethz.ch/2017/wolf_no_logo_sml.jpg",
    "wsort-05.png":
        "https://wafer.space/assets/images/news/sorting-bare-dies/robot-picking-up-die.png",
    "wsort-06.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-0.jpg",
    "wsort-10.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-4.jpg",
    "wtest-07.jpg":
        "https://wafer.space/assets/images/news/testing-dies/tt-prototype-chip-under-test.jpg",
    "wtest-08.jpg":
        "https://wafer.space/assets/images/news/testing-dies/ws-prototype-breadboard.jpg",
    # New images in the six-stop edition.
    "bas-01.jpg":
        "https://asic.ethz.ch/2024/basilisk_chip.jpg",
    "bas-04.jpg":
        "https://asic.ethz.ch/2024/basilisk_layout_sml.jpg",
    "c17-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/8/8f/Skyline_Val%C3%A8ncia.jpg",
    "cam-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/5/5a/Cambridge_-_King%27s_College_-_View_from_Great_St_Mary.jpg",
    "flam-01.jpg":
        "https://asic.ethz.ch/2025/flamingo_die.jpg",
    "flam-04.jpg":
        "https://asic.ethz.ch/2025/flamingo.jpg",
    "jp-2011.png":
        "https://raw.githubusercontent.com/ishi-kai/OpenSourceSiliconMagazine/142b84b298ee5e7402eea36babec51c444aaf0f8/Vol.1/book/images/90-epi/measure.png",
    "lc-m2.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/12/cw340_hyperdebug.jpg",
    "lc-m3.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/12/shield.jpg",
    "ld-m2.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/11/OT-ES-Triptych-2-RELEASED-1.jpg",
    "ld-m3.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/11/2024-01-30-Team-Photograph.jpg",
    "lo22-00.png":
        "https://lowrisc.org/wp-content/uploads/2026/03/6b6cUfEMUcXHJLu.png",
    "lt-12.png":
        "https://lowrisc.org/wp-content/uploads/2024/05/silicon_hu4b2861fa5fa60a78493b7fe668e40391_2184605_2000x0_resize_box_2.png",
    "lt-m0.png":
        "https://lowrisc.org/wp-content/uploads/2026/01/earl_grey.png",
    "ltwo-00.jpg":
        "https://lowrisc.org/wp-content/uploads/2025/05/43A0392-scaled-1.jpg",
    "lw-57.jpg":
        "https://lowrisc.org/wp-content/uploads/2026/04/PXL_20260414_080558235-scaled.jpg",
    "lw-84.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/06/Rob-Mullins.bak-scaled.jpg",
    "lw-87.jpg":
        "https://lowrisc.org/wp-content/uploads/2024/06/Gavin-Ferris.bak.jpg",
    "lx-02.png":
        "https://lowrisc.org/wp-content/uploads/2024/11/IMG_4014_transparent-edits-scaled.png",
    "mv-02.jpg":
        "https://www.mattvenn.net/matt_photo.jpg",
    "oa-03.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/EF-at-ocx.jpg",
    "od-01.png":
        "https://docs.openhwgroup.org/projects/core-v-mcu-devkit-user-manual/en/latest/_images/20230829_Core-V-Dev-Kit-Render-top.png",
    "od-02.png":
        "https://docs.openhwgroup.org/projects/core-v-mcu-devkit-user-manual/en/latest/_images/20230829_Core-V-Dev-Kit-Render-GG-Main.png",
    "oo-00.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/06/rvo.jpeg",
    "op-11.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/ocxteam.jpeg",
    "op-13.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/Open-Chain-2026.jpeg",
    "op-14.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/LatchUp-2026.jpeg",
    "op-16.jpg":
        "https://openhwfoundation.org/wp-content/uploads/2026/05/1774350980193.jpeg",
    "orick-44.webp":
        "https://riscv.org/wp-content/uploads/2024/11/Rick_OConnor-sq-300x300-1.webp",
    "orvo-04.jpg":
        "https://riscvottawa.ca/people/mike-thompson.jpg",
    "ott-07.jpg":
        "https://upload.wikimedia.org/wikipedia/commons/a/ab/Skyline_view_of_Downtown_Ottawa_from_Parliament_Hill_-_July_2010.jpg",
    "ov-00.png":
        "https://docs.openhwgroup.org/projects/core-v-verif/en/latest/_images/ri5cy_tb.png",
    "pg-12.jpg":
        "https://pulp-platform.org/img/gallery/efclsummer2024/audience.jpg",
    "t116-12.jpg":
        "https://tinytapeout.com/news/vensa-sg-nov-dec-2026/images/7.jpg",
    "t119-03.jpg":
        "https://tinytapeout.com/news/ieee-guatemala/images/pat.jpg",
    "t123-02.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/matt.jpg",
    "t123-04.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/b.jpg",
    "t123-07.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/e.jpg",
    "t123-08.jpg":
        "https://tinytapeout.com/news/chipathon-rtu/images/f.jpg",
    "team-00.jpg":
        "https://pulp-platform.org/img/team/luca2.jpeg",
    "team-01.jpg":
        "https://pulp-platform.org/img/team/davide3.jpeg",
    "tkit-07.jpg":
        "https://tinytapeout.com/news/tt-lending-library/images/7segment-pmod.jpg",
    "tr-01.jpg":
        "https://tinytapeout.com/news/2025-review/images/header.jpeg",
    "w11-00.png":
        "https://wafer.space/assets/images/news/3v3-sram/sram-3v3-render.png",
    "w11-09.png":
        "https://wafer.space/assets/images/news/3v3-sram/sram_testbench.png",
    "w14-10.png":
        "https://wafer.space/assets/images/news/testing-dies/tester-results-1.png",
    "w19-05.jpg":
        "https://wafer.space/assets/images/slots/0p5x0p5_gelpack.jpg",
    "w25-10.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/die-glueing-to-cob.jpg",
    "w25-14.jpg":
        "https://wafer.space/assets/images/news/chip-on-board-progress/cob-bonded-top-view.jpg",
    "wsort-08.jpg":
        "https://wafer.space/assets/images/news/sorting-bare-dies/wafer-progress-2.jpg",
}
TOUR_URLS = frozenset(TOUR_FILES.values()) | {ISHI_SLIDES, OPENHW_SLIDES}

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
            and (parts.netloc in WEB_HOSTS or url in PROFILE_MEDIA or url in TOUR_URLS
                 or url in (EDITOR_PHOTO, USP_JPEG)),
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


def matches_pin(asset, size, sha):
    """Match each byte length with its own reviewed digest. Never match on appearance."""
    if size == asset.get("size_bytes", size) and sha == asset["sha256"]:
        return True
    alt = asset.get("alternate_jpeg")
    return bool(alt and asset.get("id", "").startswith("tour-")
                and Path(asset["path"]).name in DUAL_JPEGS
                and (size, sha) == (alt["size_bytes"], alt["sha256"]))


def check_tour_file(number, asset, path):
    """Check the precise tour site, local cache slot and approved reuse."""
    url = asset["download_url"]
    licenses = {"CC-BY-4.0": "https://creativecommons.org/licenses/by/4.0/",
                "CC-BY-SA-4.0": "https://creativecommons.org/licenses/by-sa/4.0/"}
    if asset.get("license") in licenses:
        require(asset["license_url"] == licenses[asset["license"]] and asset.get("modifications"),
                "Check the city license and crop credit")
    require(number in ("000", "123", "999") and path.parts[3:5] == ("tour", "web")
            and asset["id"] == "tour-" + path.stem and asset.get("creator")
            and asset.get("credit_text") and asset.get("license") and asset.get("accessed")
            and (asset["license"] in ("CC0-1.0", "Public domain", *licenses) or asset.get("permission", "").strip())
            and type(asset.get("size_bytes")) is int and 0 < asset["size_bytes"] <= WEB_LIMIT,
            "Check the World Tour placement and permission")
    dimensions = asset.get("dimensions")
    # The historical four-stop edition used this 9280-pixel microscope photograph.
    limit = 9280 if path.name == "idie-03.jpg" else 8192
    require(isinstance(dimensions, list) and len(dimensions) == 2
            and all(type(i) is int and 0 < i <= limit for i in dimensions),
            "Check tour dimensions")
    if asset.get("tour_offset", 0) > 0:
        require(asset.get("permission", "").strip(), "Missing World Tour editorial permission")
    if "alternate_jpeg" in asset:
        alt = asset["alternate_jpeg"]
        require(path.name in DUAL_JPEGS and url.startswith("https://lowrisc.org/wp-content/")
                and isinstance(alt, dict) and type(alt.get("size_bytes")) is int
                and 0 < alt["size_bytes"] <= WEB_LIMIT
                and re.fullmatch("[0-9a-f]{64}", alt.get("sha256", ""))
                and alt["sha256"] != asset["sha256"], "Invalid lowRISC JPEG pin")
    if url == OPENHW_SLIDES:
        require(path.name == "rick12-277.png" and asset.get("extract") == OPENHW_FIGURE
                and asset["source_url"] == url + "#page=12", "Check the OpenHW slide figure")
    elif url == ISHI_SLIDES:
        spec = asset.get("extract", {})
        page, obj = spec.get("page"), spec.get("object")
        require(type(page) is int and type(obj) is int and obj in ISHI_IMAGES.get(page, ())
                and path.name == f"slide-{page}-{obj}.jpg" and spec.get("pdf_sha256") == ISHI_DIGEST
                and asset["source_url"] == f"{url}#page={page}", "Check ISHI-KAI source and image number")
    else:
        require(TOUR_FILES.get(path.name) == url and "extract" not in asset, "Check the tour image source")
    return WEB_LIMIT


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
    if "alternate_jpeg" in asset:
        require(mode == "web" and path.parts[3] == "tour", "Only approved tour photos allow a second pin")
    if mode == "web":
        url = asset["download_url"]
        origin(url)
        if path.parts[3] == "tour" or name.startswith("tour-") or url in TOUR_URLS:
            return check_tour_file(number, asset, path)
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
