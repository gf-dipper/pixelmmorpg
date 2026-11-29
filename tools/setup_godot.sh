#!/usr/bin/env bash
# Install the pinned Godot engine (docs/ARCHITECTURE.md A-001) and verify its checksum.
# Usage: tools/setup_godot.sh            -> installs to $GODOT_INSTALL_DIR (default ~/.local/share/godot/4.7.2-stable)
# Prints the binary path on the last line. Linux x86_64 only (CI and cloud sessions).
set -euo pipefail

GODOT_VERSION="4.7.2-stable"
GODOT_ZIP="Godot_v${GODOT_VERSION}_linux.x86_64.zip"
GODOT_SHA512="9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65"
GODOT_URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${GODOT_ZIP}"
INSTALL_DIR="${GODOT_INSTALL_DIR:-$HOME/.local/share/godot/${GODOT_VERSION}}"
BIN="${INSTALL_DIR}/godot"

if [[ -x "$BIN" ]] && "$BIN" --headless --version 2>/dev/null | grep -q "^4\.7\.2\.stable"; then
  echo "Godot ${GODOT_VERSION} already installed"
  echo "$BIN"
  exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading ${GODOT_URL}"
curl -fsSL --retry 4 --retry-delay 2 -o "${tmp}/${GODOT_ZIP}" "$GODOT_URL"
echo "${GODOT_SHA512}  ${tmp}/${GODOT_ZIP}" | sha512sum -c -

mkdir -p "$INSTALL_DIR"
unzip -o -q "${tmp}/${GODOT_ZIP}" -d "$tmp"
mv "${tmp}/Godot_v${GODOT_VERSION}_linux.x86_64" "$BIN"
chmod +x "$BIN"

"$BIN" --headless --version | grep -q "^4\.7\.2\.stable" || { echo "Unexpected Godot version" >&2; exit 1; }
echo "Installed Godot ${GODOT_VERSION}"
echo "$BIN"
