#!/bin/bash
set -euo pipefail

D2_DIR="$HOME/.wine-d2/drive_c/Diablo II"
VER_FILE="$HOME/.cnc-ddraw-version"
RELEASE_BASE="https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download"

# Never patch while Diablo II is running
if pgrep -fi "Game\.exe|Diablo II\.exe" >/dev/null 2>&1; then
  exit 0
fi

LATEST_TAG="$(curl -fsSL "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/latest" \
  | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
CURRENT_TAG="$(cat "$VER_FILE" 2>/dev/null || true)"

if [ -n "$LATEST_TAG" ] && [ "$LATEST_TAG" != "$CURRENT_TAG" ] && [ -d "$D2_DIR" ]; then
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  curl -fL -o "$TMP_DIR/cnc-ddraw.zip" "${RELEASE_BASE}/cnc-ddraw.zip"
  curl -fL -o "$TMP_DIR/proxy-dlls.zip" "${RELEASE_BASE}/proxy-dlls.zip"

  cp -f "$D2_DIR/ddraw.dll" "$D2_DIR/ddraw.dll.bak" 2>/dev/null || true
  cp -f "$D2_DIR/winmm.dll" "$D2_DIR/winmm.dll.bak" 2>/dev/null || true

  unzip -o "$TMP_DIR/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
  unzip -oj "$TMP_DIR/proxy-dlls.zip" "Diablo II/winmm.dll" -d "$D2_DIR/"

  echo "$LATEST_TAG" > "$VER_FILE"
fi