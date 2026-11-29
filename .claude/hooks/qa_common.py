"""Shared helpers for the QA guard hooks (docs/AGENT_RULES.md 2.1)."""
from __future__ import annotations

import os
import subprocess
from pathlib import Path

# The only repository paths the QA Engineer may change.
ALLOWED_PREFIXES: tuple[str, ...] = ("game/tests/", "tools/qa/", "docs/qa/")


def repo_root_for(path: Path) -> Path | None:
    """Git top-level (works inside linked worktrees) for the nearest existing parent of path."""
    probe = path if path.is_dir() else path.parent
    while not probe.exists() and probe != probe.parent:
        probe = probe.parent
    try:
        out = subprocess.run(
            ["git", "-C", str(probe), "rev-parse", "--show-toplevel"],
            capture_output=True, text=True, check=True, timeout=10,
        ).stdout.strip()
    except (subprocess.SubprocessError, OSError):
        return None
    return Path(out).resolve() if out else None


def default_root(payload: dict) -> Path:
    cwd = payload.get("cwd") or os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
    return repo_root_for(Path(cwd)) or Path(cwd).resolve()


def rel_to_repo(path_str: str, base: Path) -> str | None:
    """Repository-relative POSIX path, or None if the path is outside any repository."""
    path = Path(path_str)
    if not path.is_absolute():
        path = base / path
    path = path.resolve()
    root = repo_root_for(path)
    if root is None:
        return None
    try:
        return path.relative_to(root).as_posix()
    except ValueError:
        return None


def is_allowed_rel(rel: str | None) -> bool:
    return rel is not None and any(rel.startswith(p) for p in ALLOWED_PREFIXES)
