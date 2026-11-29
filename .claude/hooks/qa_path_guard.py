#!/usr/bin/env python3
"""PreToolUse hook for the qa-engineer subagent.

Blocks Edit/Write/NotebookEdit outside the QA-owned paths, enforcing the rule in
docs/AGENT_RULES.md section 2.1: QA must not modify developer code.

Exit codes (Claude Code hook protocol):
  0 -> allow
  2 -> block; stderr is shown to the agent as the reason
"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

ALLOWED_PREFIXES = ("game/tests/", "tools/qa/", "docs/qa/")


def project_root(payload: dict) -> Path:
    root = os.environ.get("CLAUDE_PROJECT_DIR") or payload.get("cwd") or os.getcwd()
    return Path(root).resolve()


def target_path(payload: dict) -> str | None:
    tool_input = payload.get("tool_input") or {}
    return tool_input.get("file_path") or tool_input.get("notebook_path")


def is_allowed(path_str: str, root: Path) -> bool:
    path = Path(path_str)
    if not path.is_absolute():
        path = root / path
    try:
        rel = path.resolve().relative_to(root).as_posix()
    except ValueError:
        return False  # outside the project
    return any(rel.startswith(prefix) for prefix in ALLOWED_PREFIXES)


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        print("qa_path_guard: invalid hook payload, blocking for safety", file=sys.stderr)
        return 2

    path_str = target_path(payload)
    if not path_str:
        return 0

    if is_allowed(path_str, project_root(payload)):
        return 0

    print(
        f"QA path guard: '{path_str}' is outside the QA-writable area "
        f"({', '.join(ALLOWED_PREFIXES)}). QA must not modify developer code "
        "(docs/AGENT_RULES.md 2.1). Describe the fix in a bug report under docs/qa/bugs/ "
        "and hand it off to the lead-programmer.",
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    sys.exit(main())
