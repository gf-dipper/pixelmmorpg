#!/usr/bin/env python3
"""Coordinator gate for integrating QA work (docs/AGENT_RULES.md 2.1).

Lists every file the QA Engineer changed in its worktree - uncommitted changes, untracked files and
commits on top of the base revision - and rejects the integration if any lies outside
game/tests/, tools/qa/, docs/qa/. With --copy-to, copies the allowed files into the target checkout
(only when nothing was rejected, unless --allowed-only).

Usage:
  python3 tools/ci/qa_integration_gate.py <qa_worktree> [--base <rev>] [--copy-to <checkout>] [--allowed-only]
Exit code 0 = clean, 1 = disallowed changes found, 2 = usage/git error.
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

ALLOWED_PREFIXES = ("game/tests/", "tools/qa/", "docs/qa/")


def git(root: Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True, check=True).stdout


def changed_files(worktree: Path, base: str) -> dict[str, str]:
    """path -> status ('M', 'A', 'D', '?', 'C' for committed)."""
    files: dict[str, str] = {}
    for line in git(worktree, "status", "--porcelain", "-uall", "-z").split("\0"):
        if len(line) >= 4:
            code = line[:2].strip() or "M"
            files[line[3:]] = "?" if code == "??" else ("D" if "D" in code else code[0])
    for path in git(worktree, "diff", "--name-only", f"{base}..HEAD").splitlines():
        files.setdefault(path, "C")
    return files


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("worktree", type=Path)
    parser.add_argument("--base", default=None, help="base revision (default: merge-base with the main checkout HEAD)")
    parser.add_argument("--copy-to", type=Path, default=None)
    parser.add_argument("--allowed-only", action="store_true", help="copy allowed files even if others were rejected")
    args = parser.parse_args(argv)

    wt = args.worktree.resolve()
    try:
        base = args.base or git(wt, "merge-base", "HEAD", git(args.copy_to or wt, "rev-parse", "HEAD").strip()).strip()
        files = changed_files(wt, base)
    except subprocess.CalledProcessError as exc:
        print(f"ERROR: git failed: {exc.stderr.strip()}", file=sys.stderr)
        return 2

    allowed = {p: s for p, s in files.items() if p.startswith(ALLOWED_PREFIXES)}
    rejected = {p: s for p, s in files.items() if p not in allowed}
    for p, s in sorted(allowed.items()):
        print(f"OK      [{s}] {p}")
    for p, s in sorted(rejected.items()):
        print(f"REJECT  [{s}] {p}")
    print(f"\nQA changes: {len(allowed)} allowed, {len(rejected)} rejected")

    if args.copy_to and (not rejected or args.allowed_only):
        dest_root = args.copy_to.resolve()
        for p, s in sorted(allowed.items()):
            src, dst = wt / p, dest_root / p
            if s == "D":
                if dst.exists():
                    dst.unlink()
                    print(f"deleted {p}")
            elif src.is_file():
                dst.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dst)
                print(f"copied  {p}")
    elif args.copy_to:
        print("Nothing copied: rejected changes present (use --allowed-only to copy the allowed part).")
    return 1 if rejected else 0


if __name__ == "__main__":
    sys.exit(main())
