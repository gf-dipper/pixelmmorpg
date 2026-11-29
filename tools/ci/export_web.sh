#!/usr/bin/env bash
# Build the browser version of the game (Godot 4.7.2 Web export, single-threaded) and lay it out for
# artifact hosting: binaries use served extensions and stay under the 15 MB per-file limit.
#   tools/ci/export_web.sh <out_dir>
# Needs the 4.7.2 export templates (web_nothreads_release.zip) under
# ~/.local/share/godot/export_templates/4.7.2.stable/ (from the checksum-verified official .tpz).
# Output: <out_dir>/game.html (page body, wrapped by the host), index.js, audio worklets,
#         game.pck.wasm (the .pck), engine.gz.wasm (gzip of index.wasm; decompressed in the browser by game.html).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
OUT="${1:?usage: $0 <out_dir>}"
GODOT="${GODOT_BIN:-godot}"
RAW="$ROOT/build/web"
mkdir -p "$RAW" "$OUT"
"$GODOT" --headless --path "$ROOT/game" --import >/dev/null 2>&1 || true
"$GODOT" --headless --path "$ROOT/game" --export-release "Web" "$RAW/index.html" >/dev/null 2>&1
cp "$RAW/index.js" "$RAW/index.audio.worklet.js" "$RAW/index.audio.position.worklet.js" "$OUT/"
cp "$RAW/index.pck" "$OUT/game.pck.wasm"
gzip -9 -c "$RAW/index.wasm" > "$OUT/engine.gz.wasm"
# Keep the file sizes the loader uses for progress in sync with this build.
python3 - "$ROOT/web/game.html" "$OUT/game.html" "$(stat -c %s "$RAW/index.pck")" "$(stat -c %s "$RAW/index.wasm")" <<'PY'
import re, sys
src, dst, pck, wasm = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
s = open(src, encoding="utf-8").read()
s = re.sub(r"fileSizes: \{[^}]*\}", "fileSizes: { 'index.pck': %s, 'index.wasm': %s }" % (pck, wasm), s)
open(dst, "w", encoding="utf-8").write(s)
PY
ls -la "$OUT"
