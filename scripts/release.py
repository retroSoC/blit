# SPDX-License-Identifier: MIT
"""Prepare a local, human-reviewed release candidate. No tags or uploads."""
from pathlib import Path
import re
import shutil
from tempfile import TemporaryDirectory

from common import check_issue, cli, confined, digest, git, output_path, parser, read_json, write_json
from structure import records, require
from verify import verify


def reviewed(issue, version, approval, revision, pdf_hash, notes_hash):
    require(issue["id"] != "000" and issue["status"] == "reviewed" and issue["publication_date"],
            "Only a reviewed regular issue with a date can be packaged")
    require(re.fullmatch(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)", version),
            "Use a numeric MAJOR.MINOR.PATCH version")
    require(approval["schema_version"] == 1 and approval["decision"] == "approved"
            and approval["reviewer"].strip()
            and approval["issue"] == issue["id"] and approval["version"] == version
            and approval["revision"] == revision and approval["pdf_sha256"] == pdf_hash
            and approval["notes_sha256"] == notes_hash
            and set(approval["checks"]) >= {"editorial", "technical", "visual", "rights"},
            "Missing or stale human review record")
    return f"issue-{issue['id']}-v{version}"


def prepare(args):
    src = check_issue(args.issue)
    issue = read_json(src / "issue.json")
    require(args.issue != "000" and issue["status"] == "reviewed", "Prototype release is disabled")
    require(args.version and args.review and args.notes, "Supply --version, --review and --notes")
    revision = git("rev-parse", "--verify", "HEAD")
    require(revision and git("status", "--porcelain") == "", "A clean, committed checkout is required")
    out = output_path(args.issue, custom=args.out_dir)
    info, warnings = verify(args.issue, out)
    require(not warnings and info["dirty"] is False, "Need a clean public build with no warnings")
    issue, assets, _ = records(args.issue, "public")
    notes = confined(args.notes, src / "release-notes")
    require(notes.suffix == ".md" and notes.read_text(encoding="utf-8").strip()
            and git("ls-files", "--error-unmatch", "--", notes.as_posix()) == notes.as_posix(),
            "Use a tracked public release-notes Markdown file")
    approval = read_json(args.review)
    tag = reviewed(issue, args.version, approval, revision,
                   info["pdf_sha256"], digest(notes))
    require(git("tag", "--list", tag) == "", "Local version tag is occupied or unavailable")
    dest = confined(Path("build") / args.issue / "candidates" / tag, "build")
    require(not dest.exists(), "Preserve the existing candidate")
    if getattr(args, "check_only", False):
        # Reuse the packaging preflight, but stop before any candidate writes.
        require(git("rev-parse", "HEAD") == revision and git("status", "--porcelain") == "",
                "Repository moved during preflight")
        return dict(message="Local checks passed. Authenticate the independent reviewer separately.",
                    issue=args.issue, version=args.version, revision=revision, pages=info["pages"],
                    proof=str(out / f"blit-{args.issue}.pdf"), pdf_sha256=info["pdf_sha256"],
                    notes_sha256=approval["notes_sha256"], tag=tag, warnings=warnings,
                    human_authority="unverified", packaged=False, published=False)
    dest.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=dest.parent) as temp:
        folder = Path(temp) / tag
        folder.mkdir()
        pdf = f"blit-{args.issue}.pdf"
        shutil.copyfile(out / pdf, folder / pdf)
        shutil.copyfile(notes, folder / "NOTES.md")
        require(digest(folder / pdf) == info["pdf_sha256"] and
                digest(folder / "NOTES.md") == approval["notes_sha256"],
                "Candidate inputs changed")
        write_json(folder / "source.json", dict(schema_version=1, tag=tag, revision=revision,
                   repository=issue["repository"], issue=args.issue, pdf_sha256=info["pdf_sha256"]))
        write_json(folder / "credits.json", dict(schema_version=1, assets=assets,
                   authors=issue["authors"], fonts=info["fonts"]))
        for path in {"LICENSE", "LICENSING.md", "LICENSES/CC-BY-4.0.txt",
                     *(f["license_path"] for f in info["fonts"])}:
            local = confined(path, ".")
            (folder / local).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(local, folder / local)
        sums = [f"{digest(p)}  {p.relative_to(folder).as_posix()}"
                for p in sorted(folder.rglob("*")) if p.is_file()]
        (folder / "SHA256SUMS").write_text("\n".join(sums) + "\n", encoding="utf-8", newline="\n")
        require(git("rev-parse", "HEAD") == revision and git("status", "--porcelain") == "",
                "Repository moved during packaging")
        shutil.copytree(folder, dest, copy_function=shutil.copyfile)
    return dict(message=f"Local candidate at {dest}. Human publication approval required.",
                output=str(dest), tag=tag, published=False)


if __name__ == "__main__":
    p = parser(__doc__)
    p.add_argument("--check-only", action="store_true", help="Validate inputs without creating a candidate")
    p.add_argument("--version")
    p.add_argument("--out-dir", type=Path)
    p.add_argument("--review", type=Path)
    p.add_argument("--notes", type=Path)
    cli(p, prepare)
