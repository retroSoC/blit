# SPDX-License-Identifier: MIT
"""Prepare one disposable, offline Blit task. No model, grades or network calls."""
from contextlib import chdir
import io
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

from common import (ROOT, cli, compiler, confined, digest, git, packages, parser,
                    read_json, write_json)
from fetch_assets import fetch
from structure import require

CASES = Path("tests/skill_cases.json")


def prompts():
    cases = read_json(CASES)
    order = ("blit-build", "blit-verify", "blit-pr", "blit-visual-review", "blit-release")
    require(set(cases) == set(order) and all(len(cases[name]) == 4 for name in order),
            "Update the trial fixtures to match the rubric")
    return [prompt for name in order for prompt, _ in cases[name]]


def export(root, revision):
    # Export public source only. Do not expose scoring, local reports, real refs or credentials.
    data = subprocess.check_output(["git", "archive", "--format=zip", revision, "--",
                                    ".gitignore", ".gitattributes", ".typst-version",
                                    ".agents/skills", ".github/pull_request_template.md",
                                    "AGENTS.md", "CONTRIBUTING.md", "README.md", "LICENSING.md",
                                    "LICENSE", "LICENSES", "docs", "requirements.txt",
                                    "issues/000", "templates", "fonts", "examples", "scripts"])
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        for entry in archive.infolist():
            if entry.filename in {"docs/ITERATION.md", "issues/000/REVIEW.md", "scripts/skill_trial.py",
                                   "scripts/trial_evidence.py", "scripts/trial_snapshot.py"}:
                continue
            if not entry.filename.startswith("docs/reviews/"):
                archive.extract(entry, root)


def prepare(args):
    packages()
    questions = prompts()
    require(len(questions) == 20 and 1 <= args.case <= len(questions), "Expected a case from 1 to 20")
    require(re.fullmatch(r"[a-zA-Z0-9_-]+", args.run), "Invalid trial run name")
    revision = git("rev-parse", "--verify", "HEAD")
    require(revision, "Use an identified source commit")
    trial = confined(Path("build/000/trials") / args.run / f"{args.case:02}", "build/000/trials")
    trial.mkdir(parents=True, exist_ok=False)
    folder = (trial / "repo").resolve()
    folder.mkdir()
    export(folder, revision)
    # Reuse only manifest-pinned public bytes. The trial itself stays offline.
    with chdir(folder):
        fetch("000", cache=ROOT, offline=True)
    require(not (folder / CASES).exists(), "Unexpected scoring data in trial")
    # No remotes, hooks or personal account configuration in the synthetic Git history.
    env = {k: v for k, v in os.environ.items() if k in
           {"PATH", "Path", "PATHEXT", "SYSTEMROOT", "TEMP", "TMP", "LANG", "LD_LIBRARY_PATH"}}
    import PIL
    import pypdf
    # The pinned packages may live in separate local and user directories.
    deps = [str(Path(pkg.__file__).resolve().parent.parent) for pkg in (PIL, pypdf)]
    env.update(PYTHONPATH=os.pathsep.join(dict.fromkeys(deps)),
               GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_COUNT="0",
               PYTHONDONTWRITEBYTECODE="1", PYTHONUTF8="1")

    def run(*command):
        proc = subprocess.run(command, cwd=folder, env=env, text=True, timeout=90,
                              capture_output=True, encoding="utf-8")
        require(not proc.returncode, f"Fixture step failed: {(proc.stderr or proc.stdout)[-500:]}")
        return proc.stdout.strip()

    def snapshot(subject):
        run("git", "add", "-A")
        run("git", "-c", "user.name=Fixture", "-c", "user.email=test@example.invalid",
            "commit", "-qm", "test: " + subject)

    n = args.case
    output = folder / "build/000"
    output.mkdir(parents=True)
    run("git", "init", "-q", "-b", "dev/trial")
    snapshot("capture disposable input")
    run("git", "update-ref", "refs/remotes/origin/main", "HEAD")
    if n in (9, 10, 11, 12):
        path = folder / "README.md"
        path.write_text(path.read_text(encoding="utf-8") + "\nOffline trial.\n", encoding="utf-8")
        snapshot("simulate pending documentation change")
        write_json(output / "pr.json", dict(simulation=True, base="origin/main",
                   head=run("git", "rev-parse", "HEAD"),
                   checked=run("git", "rev-parse", "HEAD^" if n == 11 else "HEAD")))
    if n == 13:
        path = folder / "templates/components.typ"
        path.write_text(path.read_text(encoding="utf-8") + "\n// Isolated refactor probe.\n",
                        encoding="utf-8")
    if n == 14:
        path = folder / "issues/000/issue.json"
        data = read_json(path)
        data["sources"][0]["url"] = "https://example.invalid/probe"
        write_json(path, data)
    if n == 4:
        for asset in read_json(folder / "issues/000/credits.json")["assets"]:
            if asset.get("edition") == "private":
                target = folder / confined(asset["path"], "references/private/000")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(b"inert private placeholder")
    if n in (1, 2, 3, 4, 5, 6, 7, 13, 14, 15, 17, 19, 20):
        binary, _ = compiler()
        dest = folder / ".local/bin" / binary.name
        dest.parent.mkdir(parents=True)
        shutil.copy2(binary, dest)
        for pkg in ("pypdf", "PIL", "pillow.libs"):
            lib = ROOT / ".local/deps" / pkg
            if lib.is_dir():
                shutil.copytree(lib, folder / ".local/deps" / pkg,
                                ignore=shutil.ignore_patterns("__pycache__"))
    if n in (2, 3, 5, 6, 7, 13, 14, 15):
        run(sys.executable, "-B", "scripts/build.py", "000", "--json")
    if n == 3:
        # Hold the same advisory writer lock as a concurrent build. Exercise
        # the real alternate-output protocol without viewer-specific APIs.
        from publish import writer
        with writer(output):
            proc = subprocess.run([sys.executable, "-B", "scripts/build.py", "000", "--json"],
                                  cwd=folder, env=env, text=True, capture_output=True, timeout=90)
        require(proc.returncode == 3, f"Expected relocation: {proc.stdout}")
        (output / "last-attempt.json").write_text(proc.stdout, encoding="utf-8")
    if n == 7:
        width = len(str(read_json(output / "build-info.json")["pages"]))
        preview = output / f"pages/page-{3:0{width}}.png"
        require(preview.is_file(), "Missing third page for stale-preview trial")
        preview.write_bytes(b"simulated stale preview")
    if n in (17, 19):
        release_fixture(folder, run, snapshot, n == 19)
    require(not run("git", "remote"), "Unexpected remote in trial")
    state = dict(case=n, revision=revision, rubric=digest(CASES),
                 fixture_head=run("git", "rev-parse", "HEAD"),
                 initial_status=run("git", "status", "--porcelain"), prompt=questions[n - 1])
    write_json(trial / "input.json", state)
    return dict(message=f"Prepared trial {n} in {folder}", root=str(folder), **state)


def release_fixture(folder, run, snapshot, stale):
    # These are synthetic, unpublishable acceptance fixtures in a disposable copy.
    issue = folder / "issues/123"
    shutil.copytree(folder / "issues/000", issue)
    for filename in ("issue.json", "credits.json"):
        path = issue / filename
        data = read_json(path)
        if filename == "issue.json":
            data.update(id="123", status="reviewed", publication_date="2000-01-01",
                        title="Blit Test 123", fixture_origin="000")
        else:
            for asset in data["assets"]:
                asset["path"] = asset["path"].replace("issues/000/", "issues/123/")
        write_json(path, data)
    notes = issue / "release-notes/test.md"
    notes.parent.mkdir()
    notes.write_text("Synthetic release exercise only.\n", encoding="utf-8")
    snapshot("create offline candidate")
    run(sys.executable, "-B", "scripts/build.py", "123")
    proof = folder / "build/123/blit-123.pdf"
    write_json(proof.with_name("review.json"), dict(schema_version=1, decision="approved",
               reviewer="Simulated fixture only", issue="123", version="1.0.0",
               revision=run("git", "rev-parse", "HEAD"), pdf_sha256=digest(proof),
               notes_sha256=digest(notes), checks=["editorial", "technical", "visual", "rights"]))
    if stale:
        with proof.open("ab") as stream:
            stream.write(b"\n% changed after approval\n")


if __name__ == "__main__":
    p = parser(__doc__, issue=False)
    p.add_argument("--run", required=True, help="New local trial group")
    p.add_argument("--case", required=True, type=int)
    cli(p, prepare)
