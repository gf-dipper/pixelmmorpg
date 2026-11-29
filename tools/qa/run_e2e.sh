#!/usr/bin/env bash
# Full M1 playthrough with the input-only bot (TASK-M1-Q3, E2E-001 automated part) - run by the coordinator/QA.
#
#   bash tools/qa/run_e2e.sh                 # uses $GODOT_BIN or `godot`
#   E2E_SPEED=16 E2E_OUT=/tmp/e2e bash tools/qa/run_e2e.sh
#
# 1. Two normal playthroughs (town -> forest -> crypt -> sanctum boss -> portal -> town) at two different
#    speed-ups; both must win, and their results must be tick-identical (determinism, frame-pacing independent).
# 2. One playthrough with an intentional death at the boss (E2E-001: >= 1 death): the bot respawns in the town
#    (D-014), walks the whole route again and must still win.
#    The respawn must take exactly 90 physics ticks ("RESPAWN delays (ticks): [90]", BUG-0005).
# 3. The bug reproductions in game/tests/repro/ (informational: "REPRODUCED" = the bug is still open,
#    "FIXED" = the fix holds; they do not change the exit code).
# Exit code: 0 = every playthrough passed, the two normal runs match and no log has a SCRIPT ERROR, 1 = otherwise.
# The CI suite (tools/ci/run_godot_tests.sh) runs both variants too: test_e2e_playthrough.gd (normal, x32) and,
# since the BUG-0001 fix (TASK-M1-Q4), test_e2e_death_playthrough.gd (intentional death, x32, HUD boss-bar checks).
# This script adds a second speed-up (determinism) and the full logs for the report.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
GODOT="${GODOT_BIN:-godot}"
SPEED="${E2E_SPEED:-16}"
OUT="${E2E_OUT:-$(mktemp -d)}"
mkdir -p "$OUT"

if ! command -v "$GODOT" >/dev/null 2>&1; then
  echo "FAIL  Godot not found. Run tools/setup_godot.sh and set GODOT_BIN." >&2
  exit 1
fi
version="$("$GODOT" --headless --version)"
if [[ "$version" != 4.7.2.stable* ]]; then
  echo "FAIL  Godot 4.7.2 stable required, found: $version" >&2
  exit 1
fi
timeout 300 "$GODOT" --headless --path "$ROOT/game" --import >"$OUT/import.log" 2>&1

failures=0

playthrough() { # name, args...
  local name="$1"; shift
  local start end status
  start=$(date +%s)
  timeout 900 "$GODOT" --headless --path "$ROOT/game" -s res://tests/e2e/run_playthrough.gd -- "$@" >"$OUT/$name.log" 2>&1
  status=$?
  end=$(date +%s)
  echo "==> $name ($*): exit $status, $((end - start)) s wall clock, log: $OUT/$name.log"
  grep -E "^(location|lantern|whispering|spore|mycelium|TOTAL|BOSS|HITS|TTK|RESPAWN)|E2E RESULT" "$OUT/$name.log" | sed 's/^/    /'
  local errors
  errors=$(grep -c "SCRIPT ERROR" "$OUT/$name.log")
  if (( errors > 0 )); then
    # BUG-0001 (closed) used to log one here when re-entering the boss arena; any SCRIPT ERROR is a failure now.
    echo "    FAIL: $errors SCRIPT ERROR line(s) in the log:"
    grep -A1 "SCRIPT ERROR" "$OUT/$name.log" | head -4 | sed 's/^/      /'
    failures=$((failures + 1))
  fi
  if (( status != 0 )); then
    failures=$((failures + 1))
  fi
}

normalized_result() { # log -> the E2E JSON line without wall-clock and speed fields
  grep "^E2E JSON:" "$1" | sed -E 's/"wall_ms":[0-9]+,?//; s/"speed":[0-9]+,?//'
}

playthrough normal_a --speed="$SPEED"
playthrough normal_b --speed=$((SPEED * 2))
if [[ "$(normalized_result "$OUT/normal_a.log")" == "$(normalized_result "$OUT/normal_b.log")" && -n "$(normalized_result "$OUT/normal_a.log")" ]]; then
  echo "==> determinism: the two normal runs are tick-identical (x$SPEED vs x$((SPEED * 2)))"
else
  echo "==> determinism: FAILED - the two normal runs differ (see the E2E JSON lines)"
  failures=$((failures + 1))
fi
playthrough with_death --speed="$SPEED" --die-in=mycelium_sanctum --events
if grep -qF "RESPAWN delays (ticks): [90]" "$OUT/with_death.log"; then
  echo "==> respawn delay: exactly 90 ticks (BUG-0005)"
else
  echo "==> respawn delay: FAILED - expected 'RESPAWN delays (ticks): [90]' in the with_death log"
  failures=$((failures + 1))
fi

echo "==> bug reproductions (exit 1 = still reproduces)"
for repro in "$ROOT"/game/tests/repro/repro_*.gd; do
  rel="res://tests/repro/$(basename "$repro")"
  timeout 120 "$GODOT" --headless --path "$ROOT/game" -s "$rel" >"$OUT/$(basename "$repro" .gd).log" 2>&1
  repro_status=$?
  echo "    $(basename "$repro"): exit $repro_status - $(grep -E "^BUG-[0-9]+ (REPRODUCED|FIXED)" "$OUT/$(basename "$repro" .gd).log" | tail -1)"
done

if (( failures > 0 )); then
  echo "E2E: FAILED ($failures)"
  exit 1
fi
echo "E2E: ALL PLAYTHROUGHS PASSED"
