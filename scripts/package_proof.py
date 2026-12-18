# SPDX-License-Identifier: MIT
"""Stage only verified public files in a fresh directory for short-lived CI review."""
import os
from pathlib import Path
import re
import shutil
import uuid

from common import cli, confined, digest, git, output_path, parser, write_json
from structure import require
from verify import names, verify


def public_report(info):
    fields = ("issue", "edition", "revision", "dirty", "typst", "typst_sha256", "python",
              "pypdf", "pillow", "timestamp", "timestamp_source", "pages", "expected_pages",
              "pdf_sha256", "outputs")
    report = {key: info[key] for key in fields}
    report["fonts"] = [{key: font[key] for key in ("family", "style", "sha256", "license_sha256")}
                       for font in info["fonts"]]
    report["warning_count"] = len(info["warnings"])
    report["schema_version"] = 1
    for key in ("BLIT_BASE_SHA", "BLIT_HEAD_SHA", "GITHUB_SHA"):
        value = os.environ.get(key)
        if value:
            require(re.fullmatch("[a-f0-9]{40}", value), f"Invalid {key}")
            report[key.lower()] = value
    if receipt := os.environ.get("BLIT_COMPARISON"):
        require(re.fullmatch(r"main|review|(?:same|review)-[0-9a-f]{64}", receipt), "Invalid receipt")
        report["comparison"] = receipt
    if os.environ.get("GITHUB_ACTIONS") == "true":
        require(info["revision"] == report["github_sha"] and info["dirty"] is False,
                "CI requires the clean tested revision")
    return report


def stage(number, source, destination):
    info, warnings = verify(number, source)
    require(not warnings, "Review warnings before packaging")
    report = public_report(info)
    target = confined(destination, Path("build") / number / "delivery")
    target.mkdir(parents=True, exist_ok=False)
    for name in names(number, info["pages"]):
        dest = target / name
        dest.parent.mkdir(exist_ok=True)
        shutil.copyfile(confined(source / name, source), dest)
        require(digest(dest) == info["outputs"][name], f"Output changed during export: {name}")
    write_json(target / "build-info.json", report)
    expected = set(info["outputs"]) | {"build-info.json"}
    actual = {p.relative_to(target).as_posix() for p in target.rglob("*") if p.is_file()}
    require(actual == expected and len(actual) == info["pages"] + (info["pages"] - 1) // 2 + 3, "Unsafe delivery set")
    return target


def package(args):
    source = output_path(args.issue, custom=args.out_dir)
    target = stage(args.issue, source, Path("build") / args.issue / "delivery" / uuid.uuid4().hex)
    return dict(output=target.as_posix(), message=f"Public package: {target}")


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--out-dir", type=Path, help="Existing public proof directory")
    cli(p, package)
