# SPDX-License-Identifier: MIT
"""Install a complete staged proof or restore the preceding managed files."""
from contextlib import contextmanager
import os
from pathlib import Path
import shutil
import uuid

from common import confined


@contextmanager
def writer(out):
    # A process exit releases the advisory lock, even after a crash.
    with confined(out / ".writer.lock", out).open("a+b") as lock:
        if os.name == "nt":
            import msvcrt
            lock.seek(0)
            try:
                msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
            except OSError as exc:
                raise BlockingIOError(str(exc)) from exc
        else:
            import fcntl
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        yield


def replace(source, target):
    # Copy into the destination directory so Windows inherits its ACL.
    tmp = target.with_name(f".{target.name}.{uuid.uuid4().hex}.tmp")
    try:
        shutil.copyfile(source, tmp)
        tmp.replace(target)
    finally:
        tmp.unlink(missing_ok=True)


def install(work, out):
    """Serialize writers and publish the manifest last. Readers also check hashes."""
    files = [p.relative_to(work) for p in work.rglob("*") if p.is_file()]
    files.sort(key=lambda p: (p.name == "build-info.json", p.suffix != ".pdf", str(p)))
    try:
        with writer(out):
            saved = work / ".previous"
            managed = set()
            for folder, pattern in (("pages", "page-*.png"), ("spreads", "[0-9]*-[0-9]*.png")):
                sub = confined(out / folder, out)
                sub.mkdir(exist_ok=True)
                managed.update(p.relative_to(out) for p in sub.glob(pattern))
            stale = sorted(managed - set(files))
            for rel in stale + files:
                dest = confined(out / rel, out)
                if dest.exists():
                    (saved / rel).parent.mkdir(exist_ok=True, parents=True)
                    shutil.copyfile(dest, saved / rel)
            changed = []
            try:
                for rel in stale + files:
                    dest = out / rel
                    if rel in stale:
                        dest.unlink()
                    else:
                        replace(work / rel, dest)
                    changed.append(rel)
            except Exception:
                try:
                    for rel in reversed(changed):
                        if (saved / rel).exists():
                            replace(saved / rel, out / rel)
                        else:
                            (out / rel).unlink()
                except OSError as err:
                    backup = out / f"recovery-{uuid.uuid4().hex}"
                    try:
                        saved.mkdir(exist_ok=True)
                        shutil.copytree(saved, backup, copy_function=shutil.copyfile)
                    except OSError as failure:
                        raise RuntimeError(f"Rollback and backup failed at {out}. Rebuild before use.") from failure
                    raise RuntimeError(f"Rollback incomplete at {out}. Previous files saved at {backup}") from err
                raise
    except (PermissionError, BlockingIOError):
        alt = confined(out / "runs" / uuid.uuid4().hex, out)
        alt.mkdir(parents=True)
        for rel in files:
            (alt / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(work / rel, alt / rel)
        return alt
    return out
