#!/usr/bin/env python3
"""PreToolUse hook (Edit/Write/NotebookEdit) for the qa-engineer subagent.

Layer 1 of the QA write restriction (docs/AGENT_RULES.md 2.1): file-editing tools may only
touch game/tests/, tools/qa/ and docs/qa/ of the repository (or linked worktree) the file is in.

Exit codes: 0 = allow, 2 = block (stderr is shown to the agent).
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from qa_common import ALLOWED_PREFIXES, default_root, is_allowed_rel, rel_to_repo  # noqa: E402


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        print("qa_path_guard: invalid hook payload, blocking for safety", file=sys.stderr)
        return 2

    tool_input = payload.get("tool_input") or {}
    path_str = tool_input.get("file_path") or tool_input.get("notebook_path")
    if not path_str:
        return 0

    if is_allowed_rel(rel_to_repo(path_str, default_root(payload))):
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
