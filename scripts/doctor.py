# SPDX-License-Identifier: MIT
"""Check the local publishing environment without installing anything."""
import platform
import shutil
import subprocess
from common import cli, compiler, fonts, git, packages, parser


def doctor(args):
    checks = {"python": platform.python_version()}
    errors = {}
    for name, probe in (("typst", lambda: compiler()[1]), ("dependencies", packages),
                        ("fonts", lambda: len(fonts()))):
        try:
            checks[name] = probe()
        except (ImportError, KeyError, ValueError, OSError, subprocess.SubprocessError) as exc:
            errors[name] = str(exc)
    checks["git"] = shutil.which("git")
    if checks["git"]:
        checks["git_version"] = git("--version")
    checks["revision"] = git("rev-parse", "--verify", "HEAD")
    optional = {name: shutil.which(name) for name in ("pdfinfo", "pdftoppm", "iverilog", "vvp", "gh")}
    lines = [f"{name}: {value}" for name, value in checks.items()]
    lines.extend(f"{k} (optional): {v or 'not found on PATH'}" for k, v in optional.items())
    lines.extend(f"ERROR {name}: {e}" for name, e in errors.items())
    return dict(message="\n".join(lines), checks=checks, optional=optional, errors=errors,
                exit_code=int(bool(errors)))


if __name__ == "__main__":
    cli(parser(__doc__, issue=False), doctor)
