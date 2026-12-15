# SPDX-License-Identifier: MIT
"""Shared command diagnostics and paths. Safe to import without PDF packages."""
import argparse
from hashlib import sha256
import importlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
if (ROOT / ".local/deps").is_dir():
    sys.path.insert(0, str(ROOT / ".local/deps"))


def digest(path):
    return sha256(Path(path).read_bytes()).hexdigest()


def read_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8"))


def write_json(path, data):
    Path(path).write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n",
                          encoding="utf-8", newline="\n")


def git(*args):
    # A source archive unpacked inside another repository has no revision.
    if not (Path.cwd() / ".git").exists() or not shutil.which("git"):
        return None
    p = subprocess.run(["git", *args], capture_output=True, text=True, encoding="utf-8")
    return p.stdout.strip() if p.returncode == 0 else None


def check_issue(value):
    if not re.fullmatch(r"[0-9]{3}", value):
        raise ValueError("Use a three-digit issue ID")
    return Path("issues") / value


def confined(path, directory):
    """Resolve paths from the repository root. Never follow links in build paths."""
    root = Path.cwd()
    directory = Path(directory).absolute()
    absolute = Path(path).absolute()
    if ".." in absolute.parts or not absolute.is_relative_to(directory):
        raise ValueError(f"Expected a path under {directory}")
    current = root
    for part in absolute.relative_to(root).parts:
        current /= part
        if current.is_symlink() or current.resolve() != current:
            raise ValueError(f"Linked path is not allowed: {current}")
    return absolute.relative_to(root)


def output_path(issue, private=False, custom=None):
    check_issue(issue)
    base = Path("build") / issue
    if private:
        base /= "private"
    out = confined(custom or base, base)
    parts = [part.casefold() for part in out.relative_to(base).parts]
    if any(p in {"private", "pages", "spreads", "comparison", "delivery", "candidates"} for p in parts):
        raise ValueError(f"Reserved output path: {out}")
    return out


def compiler():
    required = Path(".typst-version").read_text().strip()
    typst = (shutil.which(os.environ["TYPST"]) if "TYPST" in os.environ
             else shutil.which("typst") or shutil.which("typst", path=".local/bin"))
    if not typst:
        raise ValueError(f"Install Typst {required} on PATH or set TYPST to its executable")
    version = subprocess.check_output([typst, "--version"], text=True).strip()
    if version.split()[:2] != ["typst", required]:
        raise ValueError(f"Expected Typst {required}, found {version}")
    return Path(typst).resolve(), version


def packages():
    if sys.version_info < (3, 11):
        raise ValueError("Python 3.11 or newer is required")
    versions = {}
    for line in Path("requirements.txt").read_text().splitlines():
        if not line.strip() or line.startswith("#"):
            continue
        name, expected = line.split("==")
        module = "PIL" if name == "Pillow" else name
        actual = importlib.import_module(module).__version__
        if actual != expected:
            raise ValueError(f"Expected {name} {expected}, found {actual}. Install requirements.txt")
        versions[name] = actual
    return versions


def fonts():
    records = read_json("fonts/manifest.json")["fonts"]
    for font in records:
        for key, checksum in [("path", "sha256"), ("license_path", "license_sha256")]:
            path = confined(font[key], "fonts")
            if digest(path) != font[checksum]:
                raise ValueError(f"Checksum mismatch: {path}")
    on_disk = {p.as_posix() for p in Path("fonts").rglob("*")
               if p.suffix.lower() in (".ttf", ".otf", ".ttc", ".otc")}
    if not records or len(records) != len(on_disk) or on_disk != {f["path"] for f in records}:
        raise ValueError("Font directory and manifest disagree")
    return records


class CommandParser(argparse.ArgumentParser):
    def error(self, message):
        if "--json" in sys.argv:
            print(json.dumps({"exit_code": 2, "error": "Usage", "message": message}))
            self.exit(2)
        super().error(message)


def parser(description, *, issue=True, outputs=False):
    p = CommandParser(description=description)
    if issue:
        p.add_argument("issue")
    if outputs:
        p.add_argument("--out-dir", type=Path, help="Directory under the selected edition root")
        p.add_argument("--private-cover", action="store_true", help="Local proof only")
    p.add_argument("--json", action="store_true", help="Emit one JSON result")
    return p


def cli(p, command):
    os.chdir(ROOT)
    args = p.parse_args()
    try:
        result = command(args)
        code = result.get("exit_code", 0)
    except (ImportError, ValueError, OSError, KeyError, TypeError, IndexError, RuntimeError,
            AttributeError, StopIteration, subprocess.SubprocessError) as error:
        code = 1
        result = {"error": type(error).__name__, "message": str(error)}
    if args.json:
        print(json.dumps({"exit_code": code, **result}, ensure_ascii=True))
    else:
        print(result["message"], file=sys.stderr if code else sys.stdout)
    sys.exit(code)
