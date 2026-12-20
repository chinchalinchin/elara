#!/bin/bash
set -euo pipefail

WINE_VER="11.18"

echo "==> [1/6] Updating system and installing X11, OpenGL, PipeWire, and build tools..."
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y \
  xserver-xorg xinit x11-xserver-utils unclutter \
  libgl1-mesa-dri libglx-mesa0 libgl1 mesa-utils \
  alsa-utils pipewire pipewire-alsa pipewire-pulse wireplumber \
  git cmake build-essential curl unzip p7zip-full \
  unattended-upgrades apt-listchanges

echo "==> [2/6] Building and installing Box64 for Raspberry Pi 5..."
if [ ! -d "$HOME/box64" ]; then
  git clone https://github.com/ptitSeb/box64.git "$HOME/box64"
else
  git -C "$HOME/box64" pull --ff-only
fi
mkdir -p "$HOME/box64/build"
cd "$HOME/box64/build"
cmake .. -DRPI5ARM64=1 -DCMAKE_BUILD_TYPE=RelWithDebInfo
make -j4
sudo make install
sudo systemctl restart systemd-binfmt
cd "$HOME"

echo "==> [3/6] Installing Kron4ek Wine ${WINE_VER} (amd64-wow64)..."
mkdir -p "$HOME/wine"
curl -fL -o /tmp/wine.tar.xz \
  "https://github.com/Kron4ek/Wine-Builds/releases/download/${WINE_VER}/wine-${WINE_VER}-amd64-wow64.tar.xz"
rm -rf "$HOME/wine"/*
tar -xf /tmp/wine.tar.xz -C "$HOME/wine" --strip-components=1
rm -f /tmp/wine.tar.xz
if ! grep -q 'export PATH="$HOME/wine/bin:$PATH"' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/wine/bin:$PATH"' >> "$HOME/.bashrc"
fi
export PATH="$HOME/wine/bin:$PATH"

echo "==> [4/6] Building and enabling keyd..."
if [ ! -d "$HOME/keyd" ]; then
  git clone https://github.com/rvaiya/keyd.git "$HOME/keyd"
else
  git -C "$HOME/keyd" pull --ff-only
fi
cd "$HOME/keyd"
make -j4
sudo make install
sudo systemctl enable --now keyd
cd "$HOME"

echo "==> [5/6] Configuring passwordless poweroff for user d2..."
echo 'jasilynn ALL=(ALL) NOPASSWD: /sbin/poweroff, /usr/bin/systemctl poweroff' \
  | sudo tee /etc/sudoers.d/jasilynn-poweroff >/dev/null
sudo chmod 0440 /etc/sudoers.d/jasilynn-poweroff
sudo visudo -cf /etc/sudoers.d/jasilynn-poweroff

echo "==> [6/6] Enabling automatic OS security patching (unattended-upgrades)..."
sudo tee /etc/apt/apt.conf.d/20auto-upgrades >/dev/null <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

echo "==> Bootstrap complete. Reboot recommended before installing Diablo II."