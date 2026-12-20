#!/bin/bash
set -euo pipefail

export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
MOUNT_POINT="/mnt"
D2_DIR="$WINEPREFIX/drive_c/Diablo II"
PATCH_URL="http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe"
DDRAW_URL="https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip"

mount_cd() {
  sudo umount "$MOUNT_POINT" 2>/dev/null || true
  sudo mount -o ro /dev/sr0 "$MOUNT_POINT"
}

echo "==> [1/4] Initializing Wine prefix and configuring CD-ROM drive (D:)..."
box64 wineboot -u
mkdir -p "$WINEPREFIX/dosdevices"
ln -sfn "$MOUNT_POINT" "$WINEPREFIX/dosdevices/d:"
ln -sfn /dev/sr0 "$WINEPREFIX/dosdevices/d::"

read -rp "Insert Diablo II INSTALL DISC into the DVD drive and press Enter..."
mount_cd
echo "==> Launching Diablo II v1.0 installer (install to C:\\Diablo II; choose Full Install)."
echo "    Note: If prompted to swap discs mid-install, switch to a second terminal/SSH session,"
echo "    run 'sudo umount /mnt', swap the disc, then run 'sudo mount -o ro /dev/sr0 /mnt'."
box64 wine "$MOUNT_POINT/setup.exe"

# Normalize install path if WoW64 Wine defaulted to Program Files (x86)
if [ ! -d "$D2_DIR" ] && [ -d "$WINEPREFIX/drive_c/Program Files (x86)/Diablo II" ]; then
  ln -s "$WINEPREFIX/drive_c/Program Files (x86)/Diablo II" "$D2_DIR"
fi
if [ ! -d "$D2_DIR" ]; then
  echo "ERROR: Could not locate Diablo II installation directory at $D2_DIR." >&2
  exit 1
fi

echo "==> [2/4] Downloading and applying official Diablo II Patch 1.14d..."
curl -fL -o /tmp/D2Patch_114d.exe "$PATCH_URL"
box64 wine /tmp/D2Patch_114d.exe
rm -f /tmp/D2Patch_114d.exe

echo "==> [3/4] Copying .mpq archives for CD-free playback..."
for DISC_NAME in "PLAY DISC" "CINEMATICS DISC"; do
  sudo umount "$MOUNT_POINT" 2>/dev/null || true
  read -rp "Insert Diablo II ${DISC_NAME} into the DVD drive and press Enter..."
  mount_cd
  find "$MOUNT_POINT" -maxdepth 2 -iname '*.mpq' -print0 | while IFS= read -r -d '' mpq; do
    base="$(basename "$mpq" | tr '[:upper:]' '[:lower:]')"
    cp -vn "$mpq" "$D2_DIR/$base"
  done
done
chmod u+w "$D2_DIR"/*.mpq 2>/dev/null || true
sudo umount "$MOUNT_POINT" 2>/dev/null || true

echo "==> [4/4] Downloading and installing latest cnc-ddraw..."
TMP_DDRAW="$(mktemp -d)"
curl -fL -o "$TMP_DDRAW/cnc-ddraw.zip" "$DDRAW_URL"
unzip -o "$TMP_DDRAW/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
rm -rf "$TMP_DDRAW"

echo "==> Recording installed cnc-ddraw release tag..."
curl -fsSL "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/latest" \
  | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
  > "$HOME/.cnc-ddraw-version" || true

echo "==> Diablo II installation complete. You may disconnect the DVD drive."