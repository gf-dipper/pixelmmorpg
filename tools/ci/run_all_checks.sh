#!/usr/bin/env bash
# Single entry point for every automated check (local + CI). Exit code != 0 if anything fails.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

failures=()
run() {
  local name="$1"; shift
  echo "==> ${name}"
  if "$@"; then
    echo "<== ${name}: OK"
  else
    echo "<== ${name}: FAILED"
    failures+=("$name")
  fi
  echo
}

run "Studio structure"   python3 tools/ci/check_studio.py
run "Tool unit tests"    python3 -m unittest discover -s tools/tests -q
run "QA tool tests"      python3 -m unittest discover -s tools/qa/tests -q
run "Asset validation"   python3 tools/art/validate_assets.py
run "Sprite metrics"     python3 tools/qa/sprite_metrics.py
run "Data validation"    python3 tools/data/validate_data.py
run "Godot tests"        bash tools/ci/run_godot_tests.sh

if (( ${#failures[@]} )); then
  echo "FAILED: ${failures[*]}"
  exit 1
fi
echo "ALL CHECKS PASSED"
