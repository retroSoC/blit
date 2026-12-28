# SPDX-License-Identifier: MIT
"""Expire verified scratch renderings from this checkout of Issue 000."""
from contextlib import nullcontext
from hashlib import file_digest
import json
from pathlib import Path
import re
import time

from common import cli, confined, parser, read_json
from publish import writer
from verify import names

ROOT = Path("build/000")
ENABLE = ROOT / ".auto-clean"
AGE = 7 * 86400
KEEP = 2


def proof(folder, number):
    data = read_json(confined(folder / "build-info.json", folder))
    count = data["pages"]
    if (data["issue"] != number or not 0 < count <= 9999
            or set(data["outputs"]) != set(names(number, count))
            or data["pdf_sha256"] != data["outputs"][f"blit-{number}.pdf"]):
        raise ValueError("Unexpected proof manifest")
    return {folder / key: value for key, value in data["outputs"].items()}


def outputs(batch, kind):
    if kind in ("runs", "delivery"):
        return proof(batch, "000")
    data = read_json(confined(batch / "report.json", batch))
    files = {}
    if kind == "comparison":
        if data["purpose"] != "comparison-only" or data["issue"] != "000":
            raise ValueError("Unexpected comparison")
        for side in ("base", "candidate"):
            images = data["images"][side]
            if not isinstance(images, list) or not images:
                raise ValueError("Missing page hashes")
            files[batch / side / "comparison.pdf"] = data["pdf_sha256"][side]
            for i, value in enumerate(images, 1):
                files[batch / side / f"page-{i:0{len(str(len(images)))}}.png"] = value
    else:
        from layout_stress import CASES
        rehearsal = data["purpose"] == "local-editorial-rehearsal"
        cases = ("baseline", "replacement", "rehearsal") if rehearsal else CASES
        if set(data["cases"]) != set(cases):
            raise ValueError("Incomplete stress run")
        for case in cases:
            number = "999" if case != "baseline" and rehearsal else "000"
            items = proof(batch / case, number)
            if items[batch / case / f"blit-{number}.pdf"] != data["cases"][case]["pdf_sha256"]:
                raise ValueError("Stress report mismatch")
            files.update(items)
    return files


def batches(start):
    groups = {}
    for kind in ("comparison", "stress", "runs", "delivery"):
        folder = confined(ROOT / kind, ROOT)
        if not folder.is_dir():
            continue
        for batch in folder.iterdir():
            if kind != "runs" and not re.fullmatch("[0-9a-f]{32}", batch.name):
                continue
            filename = "build-info.json" if kind in ("runs", "delivery") else "report.json"
            try:
                report = confined(batch / filename, folder)
                stamp = report.stat().st_mtime
                if stamp < start:
                    continue
                key = kind
                if kind == "stress":
                    key = read_json(report)["purpose"]
                    if key not in ("local-editorial-rehearsal", "isolated-synthetic-reflow"):
                        continue
                groups.setdefault(key, []).append((stamp, batch, kind))
            except (OSError, ValueError, TypeError, KeyError):
                continue
    for group in groups.values():
        yield from sorted(group, reverse=True)[KEEP:]


def identity(info):
    return (info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns, info.st_nlink)


def checked(batch, kind, start, cutoff):
    if (batch / ".keep").exists() or batch.stat().st_mtime > cutoff:
        return {}
    files = outputs(batch, kind)
    sizes = {}
    for path, expected in files.items():
        path = confined(path, batch)
        info = path.stat()
        if not path.is_file() or not start <= info.st_mtime <= cutoff or info.st_nlink != 1:
            return {}
        with path.open("rb") as stream:
            if file_digest(stream, "sha256").hexdigest() != expected:
                return {}
        sizes[path] = info
    return sizes


def cleanup(apply=False):
    marker = confined(ENABLE, ROOT)
    if not marker.is_file():
        return dict(message="Automatic cleanup disabled", enabled=False)
    start = marker.stat().st_mtime
    cutoff = time.time() - AGE
    total = count = 0
    skipped = []
    selected = []
    log = confined(ROOT / "cleanup.jsonl", ROOT)
    with writer(ROOT) if apply else nullcontext():
        for stamp, batch, kind in batches(start):
            if stamp > cutoff or (batch / ".keep").exists():
                continue
            try:
                with writer(batch) if apply and kind == "runs" else nullcontext():
                    files = checked(batch, kind, start, cutoff)
                    if not files:
                        skipped.append(batch.as_posix())
                        continue
                    selected.append(batch.as_posix())
                    if apply:
                        with log.open("a", encoding="utf-8") as stream:
                            for path, info in files.items():
                                if ((batch / ".keep").exists()
                                        or identity(confined(path, batch).stat()) != identity(info)):
                                    raise ValueError("Changed during cleanup")
                                path.unlink()
                                count += 1
                                total += info.st_size
                                stream.write(json.dumps(dict(time=time.time(), path=path.as_posix(),
                                                             bytes=info.st_size)) + "\n")
                    else:
                        count += len(files)
                        total += sum(s.st_size for s in files.values())
            except (ValueError, OSError, KeyError, TypeError, AttributeError):
                skipped.append(batch.as_posix())
    action = "Removed" if apply else "Would remove"
    return dict(message=f"{action} {count} files ({total} bytes). Skipped {len(skipped)} batches.",
                enabled=True, apply=apply, files=count, logical_bytes=total, batches=selected, skipped=skipped)


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--apply", action="store_true", help="Delete eligible outputs and log each removal")
    cli(p, lambda args: cleanup(args.apply))
