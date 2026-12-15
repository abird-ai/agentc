"""Private Cargo targets. Seed registry profiles only; Cargo decides freshness."""

import fcntl
import os
import re
import subprocess
import sys
import tempfile
import tomllib
from pathlib import Path


def registry(lock):
    with lock.open("rb") as stream:
        packages = tomllib.load(stream)["package"]
    # Cargo's directory names do not distinguish path/git and registry crates.
    ambiguous = {p["name"] for p in packages if not p.get("source", "").startswith("registry+")}
    return {p["name"] for p in packages} - ambiguous


def units(profile, names):
    hashes = set()
    for fingerprint in (profile / ".fingerprint").iterdir():
        name, _, digest = fingerprint.name.rpartition("-")
        if name not in names or not re.fullmatch("[0-9a-f]{16}", digest):
            continue
        build = profile / "build" / fingerprint.name
        if not fingerprint.is_dir() or fingerprint.is_symlink() or build.is_symlink():
            continue
        if any(p.is_symlink() for p in fingerprint.iterdir()):
            continue
        if build.is_dir():
            if any(p.is_symlink() for p in build.rglob("*")):
                continue
            yield build
        yield fingerprint
        hashes.add(digest)
    for dep in (profile / "deps").iterdir():
        digest = dep.name.partition(".")[0].rpartition("-")[2]
        if digest in hashes and not dep.is_symlink() and dep.is_file():
            yield dep


def clone(source, stage, paths):
    # No ordinary-copy fallback: a cold build is cheaper than an unbounded copy.
    if sys.platform == "darwin":
        import ctypes

        clonefile = ctypes.CDLL(None, use_errno=True).clonefile
        for path in paths:
            dest = stage / path.relative_to(source)
            dest.parent.mkdir(exist_ok=True)
            if clonefile(os.fsencode(path), os.fsencode(dest), 0):
                raise OSError(ctypes.get_errno(), "clonefile")
    else:
        for i in range(0, len(paths), 128):
            subprocess.run(
                [
                    "cp",
                    "-a",
                    "--parents",
                    "--reflink=always",
                    "--",
                    *(p.relative_to(source) for p in paths[i : i + 128]),
                    stage,
                ],
                cwd=source,
                check=True,
                capture_output=True,
            )


def seed(source, dest, names):
    lock = source / ".cargo-lock"
    if not names or not lock.is_file() or lock.resolve() != lock:
        return
    if any(p.is_symlink() for p in (source / ".fingerprint", source / "deps", source / "build")):
        return
    with lock.open("rb") as handle:
        try:
            fcntl.flock(handle, fcntl.LOCK_SH | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        if not all((source / d).is_dir() for d in (".fingerprint", "deps")):
            return
        paths = list(units(source, names))
        if not paths:
            return
        dest.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=dest.parent) as temp:
            stage = Path(temp) / "profile"
            stage.mkdir()
            clone(source, stage, paths)
            # A concurrent shell or Cargo itself may have won the first use.
            subprocess.run(["mv", "-nT", "--no-copy", "--", stage, dest], check=True)


def seed_profiles(original, root, dest, profile, targets):
    # No lockfile parsing or scan of the primary target on a warm hit.
    names = None
    for triple in dict.fromkeys(["", *targets]):
        path = dest / triple / profile
        if path.exists():
            continue
        try:
            if names is None:
                lock = original / "Cargo.lock"
                if not lock.is_file() or lock.resolve() != lock:
                    return
                names = registry(lock) & registry(root / "Cargo.lock")
            seed(original / "target" / triple / profile, path, names)
        except (OSError, ValueError, KeyError, subprocess.CalledProcessError):
            print(f"Cannot clone Cargo profile; starting cold: {path}", file=sys.stderr)
