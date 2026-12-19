# SPDX-License-Identifier: MIT
"""Validate passive Typst plates and one reviewed, byte-pinned ECOS mark."""
from hashlib import sha256
import math
from pathlib import Path
import re
from xml.etree import ElementTree as ET

from asset_records import FIRST_LIMIT, require
# The original ECOS icon uses an XML declaration, inline paint and a
# circle. Those features stay outside the general plate grammar.
ECOS_MARK_SHA256 = "77b73483ee3adcc9c5b423ecf9d946f1416a024d452a90b6b36d73da9aabe8b2"

SVG = "{http://www.w3.org/2000/svg}"
XLINK = "{http://www.w3.org/1999/xlink}href"
ELEMENTS = {"a", "svg", "defs", "symbol", "path", "g", "use", "clipPath", "rect",
            "linearGradient", "radialGradient", "stop"}
ATTRS = set("""viewBox width height id overflow transform fill fill-rule d stroke stroke-width
            stroke-dasharray stroke-linecap stroke-linejoin stroke-miterlimit stroke-dashoffset
            clip-path data-typst-label x y x1 x2 y1 y2 cx cy r fx fy fr offset stop-color
            gradientUnits spreadMethod gradientTransform href""".split()) | {XLINK}
IDENT = r"[a-zA-Z_][a-zA-Z_0-9.:-]*"


def inspect_svg(path):
    path = Path(path)
    size = path.stat().st_size
    require(0 < size <= FIRST_LIMIT, f"Invalid SVG size: {path}")
    data = path.read_bytes()
    require(len(data) == size, "SVG size changed during inspection")
    checksum = sha256(data).hexdigest()
    if checksum == ECOS_MARK_SHA256:
        # Exact canvas of https://openecos.com/res/img/web/ecos/logo.svg.
        return dict(size_bytes=size, sha256=checksum, width=550.00006, height=549.99994)
    try:
        source = data.decode("utf-8")
        require("<!" not in source and "<?" not in source and "\x00" not in source,
                "SVG declarations and embedded content are forbidden")
        root = ET.fromstring(source)
    except (UnicodeError, ET.ParseError) as exc:
        raise ValueError(f"Malformed SVG: {path}") from exc
    require(root.tag == SVG + "svg", "Expected SVG root")
    dims = []
    for key in ("width", "height"):
        value = root.get(key, "")
        require(re.fullmatch(r"[0-9]+(?:\.[0-9]+)?(?:pt|px)?", value), "Invalid SVG dimension")
        dims.append(float(value.removesuffix("pt").removesuffix("px")))
    bounds = [float(x) for x in root.get("viewBox", "").split()]
    require(len(bounds) == 4 and all(math.isfinite(x) for x in bounds)
            and all(0 < x <= 64000 for x in [*dims, *bounds[2:]]), "Invalid SVG viewBox or dimensions")
    ids, refs = set(), set()
    for e in root.iter():
        name = e.tag.removeprefix(SVG)
        require(e.tag.startswith(SVG) and name in ELEMENTS and (e is root or name != "svg")
                and e.attrib.keys() <= ATTRS and not (e.text or "").strip()
                and not (e.tail or "").strip(), f"Unsupported SVG element or attributes: {name}")
        for key, value in e.items():
            if name == "a":
                # The original roadmap has inert citations to immutable upstream revisions.
                require(key in (XLINK, "href") and re.fullmatch(
                    r"https://github\.com/retroSoC/(?:retroSoC/commit/[0-9a-f]{40}|"
                    r"\.github/blob/[0-9a-f]{40}/img/retroSoC-Roadmap\.svg)", value),
                    "Unexpected SVG citation")
            elif key == "id":
                require(re.fullmatch(IDENT, value) and value not in ids, "Invalid SVG ID")
                ids.add(value)
            elif key in (XLINK, "href"):
                require(name in ("use", "linearGradient", "radialGradient")
                        and re.fullmatch("#" + IDENT, value), "Nonlocal SVG reference")
                refs.add(value[1:])
            elif key == "stop-color":
                require(re.fullmatch(r"#[0-9a-fA-F]{3,8}", value), "Invalid SVG gradient color")
            elif key in ("fill", "stroke", "clip-path"):
                if re.fullmatch(r"url\(#" + IDENT + r"\)", value):
                    refs.add(value[5:-1])
                else:
                    require(re.fullmatch(r"none|transparent|#[0-9a-fA-F]{3,8}", value), "Invalid SVG paint")
    require(refs <= ids, "Unresolved SVG fragment")
    return dict(size_bytes=size, sha256=checksum, width=dims[0], height=dims[1])
