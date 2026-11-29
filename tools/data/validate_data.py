#!/usr/bin/env python3
"""Validate content data under game/data/ (docs/ARCHITECTURE.md A-005).

Rules (kept minimal until the Lead Programmer defines per-type schemas):
  * every *.json file parses,
  * if the top level is a list of objects (or {"entries": [...]}) each object needs a string "id",
  * ids are unique within a file and use snake_case ([a-z0-9_]).

Exit code 0 = valid, 1 = violations.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ID_PATTERN = re.compile(r"^[a-z0-9_]+$")


def entries_of(doc: object) -> list | None:
    if isinstance(doc, list):
        return doc
    if isinstance(doc, dict) and isinstance(doc.get("entries"), list):
        return doc["entries"]
    return None


def validate_file(path: Path) -> list[str]:
    try:
        doc = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return [f"invalid JSON: {exc}"]
    entries = entries_of(doc)
    if entries is None:
        return []
    errors: list[str] = []
    seen: set[str] = set()
    for index, entry in enumerate(entries):
        if not isinstance(entry, dict):
            errors.append(f"entry {index} is not an object")
            continue
        entry_id = entry.get("id")
        if not isinstance(entry_id, str) or not ID_PATTERN.match(entry_id):
            errors.append(f"entry {index} has missing or non-snake_case id: {entry_id!r}")
            continue
        if entry_id in seen:
            errors.append(f"duplicate id '{entry_id}'")
        seen.add(entry_id)
    return errors


def main(argv: list[str] | None = None) -> int:
    root = Path(argv[0]) if argv else Path(__file__).resolve().parents[2] / "game/data"
    files = sorted(root.rglob("*.json")) if root.is_dir() else []
    failed = 0
    for path in files:
        errors = validate_file(path)
        if errors:
            failed += 1
            for err in errors:
                print(f"FAIL  {path}: {err}")
        else:
            print(f"OK    {path}")
    print(f"\nData files checked: {len(files)}, failed: {failed}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
