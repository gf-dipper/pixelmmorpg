#!/usr/bin/env bash
# Capture the M1 screenshot set at 1280x720 and 1920x1080 and verify pixel-perfect scaling.
# Needs Xvfb + Mesa (software OpenGL). Usage: tools/ci/capture_m1_screens.sh <out_dir>
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="${1:?usage: $0 <out_dir>}"
GODOT="${GODOT_BIN:-godot}"
mkdir -p "$OUT"

# name | game args | input steps
SHOTS=(
  "01_lantern_hollow|--start-location=lantern_hollow|wait:40"
  "02_lantern_hollow_dialogue|--start-location=lantern_hollow --dialogue=keeper_edra|wait:40"
  "03_whispering_wilds|--start-location=whispering_wilds|wait:30,move_right:40,wait:10"
  "04_combat_attack|--start-location=whispering_wilds --spawn=12,22|wait:30,move_left:8,attack:3,wait:3"
  --start-location=spore_crypt --spawn=20,12|--start-location=spore_crypt --spawn=20,12|wait:40"
  "06_boss_arena|--start-location=mycelium_sanctum|wait:20,move_up:45,wait:50"
  "07_victory_portal|--start-location=mycelium_sanctum --boss-defeated|wait:30,move_up:120,wait:20"
  "08_victory_screen|--start-location=mycelium_sanctum --boss-defeated|wait:30,move_up:200,wait:45"
)

status=0
for res in 1280x720 1920x1080; do
  scale=$(( ${res%x*} / 640 ))
  for entry in "${SHOTS[@]}"; do
    IFS='|' read -r name args steps <<<"$entry"
    base="$OUT/${res}_${name}"
    # shellcheck disable=SC2086
    SHOT_OUT="$base" SHOT_STEPS="$steps" timeout 180 xvfb-run -a -s "-screen 0 1920x1080x24" \
      "$GODOT" --path "$ROOT/game" --rendering-driver opengl3 --resolution "$res" \
      -s "$ROOT/tools/ci/capture_window.gd" -- $args 2>&1 | grep -E "CAPTURED|SCRIPT ERROR" || true
    if [[ -f "$base.png" ]]; then
      python3 "$ROOT/tools/qa/screenshot_check.py" "$base.png" --scale "$scale" --expect-size "$res" \
        | grep -E "RESULT|non-uniform" | sed "s|^|  ${res} ${name}: |"
      python3 "$ROOT/tools/qa/screenshot_check.py" "$base.png" --scale "$scale" --expect-size "$res" >/dev/null || status=1
    else
      echo "  MISSING $base.png"; status=1
    fi
  done
done
exit $status
