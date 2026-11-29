#!/usr/bin/env bash
# Import the Godot project and run the headless GDScript test suite.
# Uses $GODOT_BIN if set, otherwise `godot` from PATH.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GODOT="${GODOT_BIN:-godot}"

if ! command -v "$GODOT" >/dev/null 2>&1; then
  echo "FAIL  Godot not found. Run tools/setup_godot.sh and set GODOT_BIN." >&2
  exit 1
fi

version="$("$GODOT" --headless --version)"
if [[ "$version" != 4.7.2.stable* ]]; then
  echo "FAIL  Godot 4.7.2 stable required, found: $version" >&2
  exit 1
fi

log="$(mktemp)"
trap 'rm -f "$log"' EXIT

# Import step (creates .godot/ cache, compiles scripts). Errors here are reported via the log check below.
timeout 300 "$GODOT" --headless --path "$ROOT/game" --import >"$log" 2>&1
import_status=$?

timeout 300 "$GODOT" --headless --path "$ROOT/game" -s res://tests/framework/runner.gd 2>&1 | tee -a "$log"
test_status=${PIPESTATUS[0]}

if grep -qE "SCRIPT ERROR|Parse Error|Failed to load script" "$log"; then
  echo "FAIL  script errors detected in Godot output:"
  grep -E "SCRIPT ERROR|Parse Error|Failed to load script" "$log" | head -20
  exit 1
fi
if [[ $import_status -ne 0 ]]; then
  echo "FAIL  Godot import exited with $import_status"
  exit 1
fi
exit "$test_status"
