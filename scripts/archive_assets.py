# SPDX-License-Identifier: MIT
"""Archive a verified set of public publication downloads outside the checkout."""
from contextlib import chdir
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory

from asset_records import kind, require
from common import ROOT, check_issue, cli, digest, parser, read_json, write_json
from fetch_assets import fetch


def archive(number, output):
    folder = check_issue(number)
    output = Path(output).resolve()
    require(not output.is_relative_to(ROOT) and not output.is_relative_to(Path.cwd())
            and not any((p / ".git").exists() for p in output.parents),
            "Select independent storage outside any Git checkout")
    require(not output.exists(), "Preserve the existing archive")
    fetch(number, check=True)
    source = folder / "credits.json"
    assets = [a for a in read_json(source)["assets"] if a.get("edition") != "private"
              and kind(a) in ("release", "web")]
    require(assets, "No downloaded assets to archive")
    output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=output.parent) as temp:
        partial = Path(temp) / "pending"
        (partial / folder).mkdir(parents=True)
        write_json(partial / source, dict(schema_version=1, assets=assets))
        for record in assets:
            dest = partial / record["path"]
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(record["path"], dest)
        with chdir(partial):
            # Recreate pinned photo windows from the archived bytes before checking the set.
            fetch(number, offline=True)
            fetch(number, check=True)
        partial.rename(output)
    return dict(message=f"Archived {len(assets)} downloads. Preserve the receipt separately.",
                credits_sha256=digest(output / source), files=len(assets), output=str(output))


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--output", type=Path, required=True)
    cli(p, lambda args: archive(args.issue, args.output))
