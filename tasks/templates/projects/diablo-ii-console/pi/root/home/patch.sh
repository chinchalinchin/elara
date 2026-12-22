#!/bin/bash
set -euo pipefail

export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
D2_DIR="$WINEPREFIX/drive_c/Diablo II"
PATCH_URL="http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe"
RELEASE_BASE="https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download"

if [ "$(id -u)" -eq 0 ]; then
  echo "ERROR: Run patch.sh as jasilynn, not root." >&2
  exit 1
fi
if [ -z "${DISPLAY:-}" ] || [ -z "${XAUTHORITY:-}" ]; then
  echo "ERROR: Export DISPLAY and XAUTHORITY before running patch.sh." >&2
  exit 1
fi

echo "==> [1/5] Downloading and applying Diablo II Patch 1.14d..."
echo "    Click OK on the patch completion modal. If BNUpdate auto-launches"
echo "    the game and shows Error 25 (Direct3D), click OK to dismiss it."
curl -fL -o /tmp/D2Patch_114d.exe "$PATCH_URL"
box64 wine /tmp/D2Patch_114d.exe
box64 wineserver -w
rm -f /tmp/D2Patch_114d.exe

echo "==> [2/5] Copying remaining .mpq archives for CD-free playback..."
for SRC in /mnt/d2-play /mnt/d2-cinematics; do
  find "$SRC" -maxdepth 2 -iname '*.mpq' -print0 | while IFS= read -r -d '' mpq; do
    base="$(basename "$mpq" | tr '[:upper:]' '[:lower:]')"
    cp -vn "$mpq" "$D2_DIR/$base"
  done
done
chmod u+w "$D2_DIR"/*.mpq 2>/dev/null || true

echo "==> [3/5] Installing cnc-ddraw and 1.14d winmm.dll proxy..."
TMP_DDRAW="$(mktemp -d)"
trap 'rm -rf "$TMP_DDRAW"' EXIT
curl -fL -o "$TMP_DDRAW/cnc-ddraw.zip" "${RELEASE_BASE}/cnc-ddraw.zip"
curl -fL -o "$TMP_DDRAW/proxy-dlls.zip" "${RELEASE_BASE}/proxy-dlls.zip"
unzip -o "$TMP_DDRAW/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
unzip -oj "$TMP_DDRAW/proxy-dlls.zip" "Diablo II/winmm.dll" -d "$D2_DIR/"

curl -fsSL "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/latest" \
  | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
  > "$HOME/.cnc-ddraw-version" || true

echo "==> [4/5] Configuring Diablo II VideoConfig renderer for DirectDraw (Render=0)..."
box64 wine reg add 'HKCU\Software\Blizzard Entertainment\Diablo II\VideoConfig' \
  /v Render /t REG_DWORD /d 0 /f
box64 wineserver -w

echo "==> [5/5] Unmounting and removing temporary disc ISOs..."
box64 wineserver -k 2>/dev/null || true
rm -f "$WINEPREFIX/dosdevices/d:" "$WINEPREFIX/dosdevices/d::"
sudo umount /mnt/d2-install /mnt/d2-play /mnt/d2-cinematics
sudo rmdir /mnt/d2-install /mnt/d2-play /mnt/d2-cinematics
rm -rf "$HOME/.d2-isos"

echo "==> Patching and cnc-ddraw installation complete."
