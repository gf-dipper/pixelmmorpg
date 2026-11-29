#!/usr/bin/env python3
"""Stop hook (runs as SubagentStop) for the qa-engineer subagent.

Layer 3 of the QA write restriction (docs/AGENT_RULES.md 2.1). When QA tries to finish, list every
changed or untracked file in its working tree (`git status --porcelain`, ignored files excluded) and
block finishing if anything lies outside game/tests/, tools/qa/, docs/qa/ - whatever tool caused it
(Edit, shell, a script, Godot). QA must restore those files (`git restore <path>`) first.

Only enforced inside a linked git worktree (QA runs with `isolation: worktree`). In the main checkout
other agents' uncommitted work would be indistinguishable, so there it only warns; the coordinator's
integration gate (tools/ci/qa_integration_gate.py) is the final check either way.

Exit codes: 0 = allow finishing, 2 = block (stderr is fed back to the agent).
"""
from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from qa_common import ALLOWED_PREFIXES, default_root, is_allowed_rel  # noqa: E402


def git(root: Path, *args: str) -> str:
    return subprocess.run(["git", "-C", str(root), *args], capture_output=True, text=True,
                          check=True, timeout=30).stdout


def changed_paths(root: Path) -> list[str]:
    paths: list[str] = []
    for line in git(root, "status", "--porcelain", "-uall", "-z").split("\0"):
        if len(line) < 4:
            continue
        paths.append(line[3:])
    return paths


def is_linked_worktree(root: Path) -> bool:
    git_dir = Path(git(root, "rev-parse", "--absolute-git-dir").strip())
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir").strip())
    return git_dir.resolve() != common.resolve()


def main() -> int:
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        payload = {}
    root = default_root(payload)
    try:
        violations = [p for p in changed_paths(root) if not is_allowed_rel(p)]
        linked = is_linked_worktree(root)
    except (subprocess.SubprocessError, OSError) as exc:
        print(f"QA change audit: could not inspect git state ({exc}); coordinator gate will decide.", file=sys.stderr)
        return 0
    if not violations:
        return 0

    listing = "\n".join(f"  - {p}" for p in violations[:30])
    message = (
        f"QA change audit: files outside {', '.join(ALLOWED_PREFIXES)} were changed:\n{listing}\n"
        "Restore them before finishing (e.g. `git restore <path>`, or delete files you created there) and "
        "report needed developer-code changes in docs/qa/bugs/ (docs/AGENT_RULES.md 2.1)."
    )
    if not linked:
        print("WARNING (main checkout, not enforced): " + message, file=sys.stderr)
        return 0
    if payload.get("stop_hook_active"):
        # Second attempt: do not loop forever; the integration gate will reject these files.
        print("QA change audit (final warning, gate will reject): " + message, file=sys.stderr)
        return 0
    print(message, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main())
