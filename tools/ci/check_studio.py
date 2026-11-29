#!/usr/bin/env python3
"""Check the AI Studio infrastructure is intact: required docs and agent definitions."""
from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

REQUIRED_DOCS = [
    "GDD.md", "ART_BIBLE.md", "WORLD.md", "ARCHITECTURE.md",
    "AGENT_RULES.md", "PROJECT_STATUS.md", "DEVLOG.md", "ROADMAP.md",
]
REQUIRED_AGENTS = [
    "art-director", "lead-programmer", "world-designer", "qa-engineer", "technical-writer",
]
REQUIRED_FIELDS = ("name", "description", "tools")


def parse_frontmatter(text: str) -> dict[str, str] | None:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None
    fields: dict[str, str] = {}
    for line in lines[1:]:
        if line.strip() == "---":
            return fields
        if line and not line[0].isspace() and ":" in line:
            key, value = line.split(":", 1)
            fields[key.strip()] = value.strip()
    return None  # unterminated


def main() -> int:
    errors: list[str] = []

    if not (ROOT / "CLAUDE.md").is_file():
        errors.append("CLAUDE.md (coordinator instructions) is missing")

    for doc in REQUIRED_DOCS:
        path = ROOT / "docs" / doc
        if not path.is_file() or not path.read_text(encoding="utf-8").strip():
            errors.append(f"docs/{doc} is missing or empty")

    for agent in REQUIRED_AGENTS:
        path = ROOT / ".claude" / "agents" / f"{agent}.md"
        if not path.is_file():
            errors.append(f"agent definition missing: {path.relative_to(ROOT)}")
            continue
        text = path.read_text(encoding="utf-8")
        fm = parse_frontmatter(text)
        if fm is None:
            errors.append(f"{path.relative_to(ROOT)}: missing or unterminated YAML frontmatter")
            continue
        for field in REQUIRED_FIELDS:
            if not fm.get(field):
                errors.append(f"{path.relative_to(ROOT)}: frontmatter field '{field}' missing")
        if fm.get("name") != agent:
            errors.append(f"{path.relative_to(ROOT)}: name '{fm.get('name')}' must equal file name '{agent}'")
        if "AGENT_RULES.md" not in text:
            errors.append(f"{path.relative_to(ROOT)}: must reference docs/AGENT_RULES.md")

    qa = ROOT / ".claude/agents/qa-engineer.md"
    qa_text = qa.read_text(encoding="utf-8") if qa.is_file() else ""
    qa_fm = parse_frontmatter(qa_text) or {}
    if qa_fm.get("isolation") != "worktree":
        errors.append("qa-engineer must run with 'isolation: worktree' (AGENT_RULES 2.1, layer 1)")
    for hook in ("qa_path_guard.py", "qa_bash_guard.py", "qa_change_audit.py"):
        if hook not in qa_text:
            errors.append(f"qa-engineer must be wired to .claude/hooks/{hook}")
        if not (ROOT / ".claude/hooks" / hook).is_file():
            errors.append(f".claude/hooks/{hook} is missing")
    if not (ROOT / "tools/ci/qa_integration_gate.py").is_file():
        errors.append("tools/ci/qa_integration_gate.py is missing (AGENT_RULES 2.1, layer 4)")

    for err in errors:
        print(f"FAIL  {err}")
    print(f"Studio check: {'OK' if not errors else f'{len(errors)} problem(s)'}")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
