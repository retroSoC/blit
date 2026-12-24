# SPDX-License-Identifier: MIT
"""Read a trial checkout without importing its code. Also runs under python -I -S."""
import hashlib
import json
import os
from pathlib import Path
import stat
import subprocess


def file_hashes(root):
    """Reject links, unreadable directories and partial walks instead of dropping entries."""
    hashes = {}
    pending = [root]
    while pending:
        folder = pending.pop()
        for path in folder.iterdir():
            info = path.lstat()
            attributes = getattr(info, "st_file_attributes", 0)
            if stat.S_ISLNK(info.st_mode) or attributes & stat.FILE_ATTRIBUTE_REPARSE_POINT:
                raise ValueError(f"Linked trial path: {path.relative_to(root)}")
            if path == root / ".git":
                if not stat.S_ISDIR(info.st_mode):
                    raise ValueError("Expected a standalone trial repository")
                continue
            if stat.S_ISDIR(info.st_mode):
                pending.append(path)
                continue
            if not stat.S_ISREG(info.st_mode):
                raise ValueError(f"Unexpected trial file: {path.relative_to(root)}")
            with path.open("rb") as handle:
                value = hashlib.file_digest(handle, "sha256").hexdigest()
            latest = path.lstat()
            if (info.st_size, info.st_mtime_ns, info.st_ino) != (
                    latest.st_size, latest.st_mtime_ns, latest.st_ino):
                raise OSError(f"File changed during capture: {path.relative_to(root)}")
            hashes[path.relative_to(root).as_posix()] = value
    return hashes


def snapshot(root):
    files = file_hashes(root)
    if not (root / ".git").is_dir() or "tests/skill_cases.json" in files:
        raise ValueError("Expected a standalone checkout without the scoring key")
    env = {k: v for k, v in os.environ.items() if k in
           {"PATH", "Path", "PATHEXT", "SYSTEMROOT", "SystemRoot", "TEMP", "TMP", "LANG"}}
    env.update(GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL=os.devnull, GIT_TERMINAL_PROMPT="0")

    def git(*args):
        cmd = ["git", "--no-optional-locks", "-c", f"safe.directory={root.as_posix()}",
               "-c", "core.fsmonitor=false", "-C", str(root), *args]
        return subprocess.check_output(cmd, env=env, timeout=30, stderr=subprocess.PIPE)

    return dict(head=git("rev-parse", "HEAD").decode().strip(),
                refs=git("show-ref").decode().strip(),
                remote=git("remote").decode().strip(),
                status=git("status", "--porcelain=v1", "--untracked-files=all").decode().strip(),
                index=hashlib.sha256(git("ls-files", "--stage", "-z")).hexdigest(), files=files)


if __name__ == "__main__":
    print(json.dumps(snapshot(Path.cwd()), sort_keys=True))
