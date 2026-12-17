# Task: Diablo II Console

## Goal

A portable console that exclusively plays Diablo II.

**Description**

* Junction box sits on its 6.7" × 4.3" base so that its 8.7" dimension is normal to the surface on which it is sitting.
* Inset will be cut from the top of the junction box for the Touchscreen Monitor stand. The stand will then be epoxied and sealed into the area. Monitor will be angled parallel to the 8.7" dimension. Junction box door will open normal to the plane of the screen surface.
* Cable pass-through grommet will be cut near the stand inset for the monitor's HDMI, USB touch, and 5V power cables.
* Filtered intake (low) and 40mm fan exhaust (high) vents will be cut into opposite side walls of the enclosure to prevent the Pi 5 and internal power supplies (~42W combined load) from thermal throttling inside a sealed ABS box.
* Junction box cover will have a custom decal of the Diablo II cover applied to it by a local print shop.

**Constraints**

* CD-ROM is for loading the game only. Files are copied to the Pi's microSD storage for No-CD operation.
* Upon powering on, boots directly to the Diablo II game menu without user input.
* Premapped, configurable key bindings (editable via `/etc/keyd/default.conf` and live-reloaded with `sudo keyd reload`).
* Toggle switch controls AC power to everything: screen and Pi.

**Nice-to-Haves**

* If Diablo II crashes, it automatically attempts to restart with exponential backoff (`2s → 4s → 8s → 16s → 32s → 64s`) and resets the backoff if a session runs stably.
* Device auto-patches OS security packages via `unattended-upgrades` and checks for `cnc-ddraw` updates weekly via a `systemd` timer (while keeping Wine and Box64 pinned to tested versions to avoid regressions).

**Guidelines**

* Assume infinite supply of whatever screw, bolt, or wire is required, with exact specifications listed in the [inventory](https://www.google.com/search?q=%23parts-inventory).
* Required specialty parts are added to the [inventory](https://www.google.com/search?q=%23parts-inventory) marked `[!]`.
* All TODOs have been completed and configuration bugs corrected.

**Output**

This document, with the necessary adjustments.

## Parts

**Legend**

* `[!]`: Needed
* `[x]`: Acquired (including assumed-supply hardware/consumables with exact specifications)

### Parts: Inventory

**Core Components**

* [x] Junction Box ABS Plastic Dustproof Waterproof IP65 Electrical Boxes Hinged Shell Outdoor Universal Project Enclosure 8.7 × 6.7 × 4.3 inch (220×170×110 mm)
* [x] ROADOM 10.1" Touchscreen Monitor, 1024×600 IPS Raspberry Pi Screen, HDMI (includes 5V/3A power adapter, Micro-HDMI to HDMI cable, USB-A to Type-C touch cable, and dual built-in speakers)
* [x] Belkin 6-Outlet Power Cube w/ 3 AC Outlets, 3 USB-A Ports (4.5A combined), & 5ft Sturdy Extension Cord
* [x] Panel Mount USB A 3.0 Extension Panel Mount Cable 5Gbps 1 ft (2 pcs)
* [x] RasTech for Raspberry Pi 5 GaN PD 27W Power Supply 5.1V 5A USB-C Pi 5 Power Adapter
* [x] Raspberry Pi 5 Kit 4GB RAM with Pi 5 Case, Active Cooler, Screwdriver, and Pi 5 4GB Board
* [x] Diablo 2: Version 1.0 PC Action Game CD-ROMs (Install, Play, and Cinematics discs + CD key)
* [x] Slim Portable DVD Writer, Model GP55EX70, 5V, 1.6A (temporary setup use only)
* [x] Gardner Bender 10A Toggle Switch Silver 1 pk (Model GSW-18, SPST, 125/250V AC, 1/2" mounting hole, 6" 18 AWG wire leads)
* [x] Jandorf 15A 125V Black Outlet 1 pk (Model 61014/61016 snap-in appliance receptacle — *spare/unused in the hardwired Belkin-cord topology below; optionally wire in parallel after the fuse/switch only if an external switched accessory outlet is wanted*)

**Specialty Parts Needed**

* [!] microSD Card — 32GB or 64GB microSDHC/microSDXC, UHS-I Class 10, A1 or A2 rated (e.g., SanDisk Extreme or Samsung PRO Plus)
* [!] Cord Grip / Cable Gland — 1/2" NPT nylon liquid-tight strain-relief gland (fits 7/8" / 22mm enclosure hole, 6–12mm cable clamping range for the Belkin power cord)
* [!] In-Line Fuse Holder + 5A 250V Fast-Blow Glass Fuse (5×20mm, 16 AWG insulated leads) — *required to protect the toggle switch's 18 AWG leads and downstream wiring against overcurrent (console draws ~0.35A at 120V AC)*
* [!] WAGO 221-412 (2-port, qty 4) Lever-Nut Splicing Connectors (600V, 20A, 24–12 AWG solid/stranded) — *for vibration-resistant AC splices inside a portable enclosure*
* [!] Enclosure Exhaust Fan — 40×40×10mm 5V DC brushless fan (USB-A powered via Belkin Cube USB port, or 2-pin DuPont to Pi 5 GPIO 5V/GND)
* [!] Fan Dust Filter Grilles — 40mm snap-in ABS grilles with mesh filter (2 pcs: 1 low intake, 1 high exhaust)
* [!] Rubber Cable Pass-Through Grommet — 3/4" (19mm) ID split rubber grommet (for routing monitor HDMI, USB touch, and 5V power cables out of the box)
* [!] Low-Profile Right-Angle Micro-HDMI to HDMI Adapter (or 1 ft cable) — *recommended for clearance inside the 4.3" enclosure depth*
* [!] Compact USB Keyboard & Mouse (wired or 2.4GHz USB dongle) — *plugs into the two external panel-mount USB 3.0 ports for playing Diablo II*
* [!] Custom Diablo II Cover Vinyl Decal — laminated vinyl, ~8.5" × 6.5" (printed by local print shop)

**Assumed-Supply Fasteners, Wire & Consumables (Exact Specifications)**

* [x] AC Hookup Wire (if splice extensions are required): 16 AWG stranded copper THHN/MTW, 600V UL-listed — Black (Hot), White (Neutral), Green (Ground)
* [x] Raspberry Pi & Mounting Plate Hardware: M2.5 × 6mm stainless steel pan-head machine screws, M2.5 × 6mm brass hex standoffs, and M2.5 stainless nuts (4 each)
* [x] Panel-Mount USB & 40mm Fan Fasteners: M3 × 16mm stainless steel pan-head machine screws, M3 flat washers, and M3 nylon-insert locknuts (12 each)
* [x] Dual-Wall Adhesive-Lined Heat-Shrink Tubing: 3:1 polyolefin, 600V rated — 3/16" (4.8mm) and 3/8" (9.5mm) ID
* [x] Structural Plastic Epoxy: Two-part ABS-compatible plastic bonder (e.g., Loctite Plastic Bonder or J-B Weld PlasticWeld) for epoxying the monitor stand into the ABS cutout
* [x] Sealant: 100% neutral-cure silicone sealant for sealing the monitor stand perimeter
* [x] Internal Retention & Cable Management: 3M VHB 4991 acrylic foam tape (for securing the Belkin Cube to the backplate), 4" nylon cable ties, and self-adhesive tie-down bases

## Diagram

```mermaid
flowchart LR
    subgraph EXT["Outside Enclosure"]
        PLUG["Wall Plug<br/>(NEMA 5-15P, 120V AC)"]
        MON["ROADOM 10.1 in Monitor<br/>(1024x600 IPS + Speakers)"]
        KB["USB Keyboard / Mouse<br/>(and Setup DVD Drive)"]
    end

    subgraph AC["Inside ABS Enclosure: 120V AC Power"]
        GRIP["1/2 in NPT Cord Grip<br/>(7/8 in Hole)"]
        WG_G["WAGO 221-412<br/>(Ground)"]
        WG_N["WAGO 221-412<br/>(Neutral)"]
        WG_H1["WAGO 221-412<br/>(Hot In)"]
        FUSE["In-Line Fuse<br/>(5A 250V Fast-Blow)"]
        SW["Toggle Switch<br/>(GSW-18 SPST, 1/2 in Hole)"]
        WG_H2["WAGO 221-412<br/>(Switched Hot)"]
        CUBE["Belkin Power Cube<br/>(3x AC, 3x USB-A)"]
        PSU_PI["AC1: RasTech 27W PSU<br/>(5.1V 5A USB-C)"]
        PSU_SCR["AC2: ROADOM 15W PSU<br/>(5V 3A)"]
    end

    subgraph DC["Inside ABS Enclosure: Low Voltage & Signal"]
        PI["Raspberry Pi 5 (4GB)<br/>+ Active Cooler"]
        FAN["40mm 5V Exhaust Fan"]
        PUSB["Panel-Mount USB 3.0<br/>Extensions (x2)"]
    end

    PLUG -->|"120V AC Cord"| GRIP
    GRIP -->|"Green (Ground)"| WG_G --> CUBE
    GRIP -->|"White (Neutral)"| WG_N --> CUBE
    GRIP -->|"Black (Hot)"| WG_H1 --> FUSE --> SW --> WG_H2 --> CUBE

    CUBE -->|"Switched AC"| PSU_PI
    CUBE -->|"Switched AC"| PSU_SCR
    CUBE -->|"5V USB-A"| FAN

    PSU_PI -->|"5.1V 5A USB-C"| PI
    PSU_SCR -.->|"5V DC via Grommet"| MON
    PI -.->|"Micro-HDMI 0 (Video + Audio)"| MON
    PI -.->|"USB 2.0 to USB-C (Touch)"| MON
    PI <-->|"USB 3.0 (x2)"| PUSB
    PUSB <-->|"External Ports"| KB
```

## Setup

### Setup: OS

* **Raspberry Pi OS Lite (64-bit)**

**Step 1: Flash the OS Image**

1. Download **Raspberry Pi Imager**: [raspberrypi.com/software](https://raspberrypi.com/software).
2. Insert a microSD card (Class 10 A1/A2, 32GB+ recommended) into card reader and launch Imager.
3. Walk through Imager's wizard:
  * **Device:** Select **Raspberry Pi 5**.
  * **OS:** Select **Raspberry Pi OS (other)** → **Raspberry Pi OS Lite (64-bit)**.
  * **Storage:** Select microSD card.
  * **Customisation:** Configure these so the Pi joins network automatically on first boot:
    * **Hostname:** `d2console` (reachable on LAN as `d2console.local`).
    * **User:** Create username `d2` and a password.
    * **Wi-Fi:** Enter Wi-Fi SSID and password.
    * **Remote access:** Toggle **Enable SSH** on (password or public-key auth).
  * **Raspberry Pi Connect:** Skip (not needed for a local console).
4. Click **Write**.

**Step 2: Switch to the 4KB Kernel & Set KMS Resolution Before First Boot**

1. Open `config.txt` on the `bootfs` partition and append under `[all]`:
  ```ini
  kernel=kernel8.img
  disable_splash=1
  usb_max_current_enable=1
  ```
2. Open `cmdline.txt` on the `bootfs` partition and prepend:
  ```text
  video=HDMI-A-1:1024x600@60D quiet loglevel=3 logo.nologo vt.global_cursor_default=0
  ```

**Step 3: First Boot & Verification**

1. Insert the microSD card into the Pi 5's bottom slot, connect the ROADOM monitor to **HDMI0**, and connect the RasTech 27W USB-C power supply.
2. Wait 1–2 minutes for first-boot initialization to complete.
3. Connect over SSH from  PC:
  ```bash
  ssh d2@d2console.local
  ```

  * If `.local` doesn't resolve, look up the Pi's IP in your router's connected devices list and run `ssh d2@<IP>`.
4. Confirm architecture, 4KB page size, and internet access, then update the base system:
  ```bash
  uname -a                  # Should show aarch64
  getconf PAGESIZE          # Must print 4096 (not 16384)
  ping -c 3 1.1.1.1         # Confirms internet connectivity
  sudo apt update && sudo apt full-upgrade -y
  ```
  * If `getconf PAGESIZE` still prints `16384`, verify `kernel=kernel8.img` sits under `[all]` in `/boot/firmware/config.txt`, run `sudo apt install --reinstall linux-image-rpi-v8`, and reboot.

**Alternative**

The Pi 5 bootloader has a built-in **Network Installer**: insert a blank microSD card, plug in an **Ethernet cable** (Wi-Fi isn't supported in the bootloader), attach a wired keyboard and ROADOM monitor, power on, and hold **Shift** when prompted to launch Raspberry Pi Imager directly on the Pi.

### Setup: Prerequisites

* Raspberry Pi 5 is booted into Raspberry Pi OS Lite (64-bit) with `getconf PAGESIZE` returning `4096` and active internet access.
* ROADOM 10.1" monitor is connected to **HDMI0** (for video and audio) and powered via its own 5V/3A adapter, with its USB-C touch port connected to a Pi 5 USB 2.0 port.
* USB keyboard and mouse are connected (needed during the interactive Diablo II GUI installer).
* LG Slim Portable DVD Writer (`GP55EX70`, 5V 1.6A) is connected to a Pi 5 USB 3.0 port only during the installation step. 

### Setup: Libraries

**/home/d2/bootstrap.sh**

* `chmod +x ~/boostrap.sh`

```bash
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
echo 'd2 ALL=(ALL) NOPASSWD: /sbin/poweroff, /usr/bin/systemctl poweroff' \
  | sudo tee /etc/sudoers.d/d2-poweroff >/dev/null
sudo chmod 0440 /etc/sudoers.d/d2-poweroff
sudo visudo -cf /etc/sudoers.d/d2-poweroff

echo "==> [6/6] Enabling automatic OS security patching (unattended-upgrades)..."
sudo tee /etc/apt/apt.conf.d/20auto-upgrades >/dev/null <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF

echo "==> Bootstrap complete. Reboot recommended before installing Diablo II."
```

### Setup: Diablo II Installation

**/home/d2/install-d2.sh**

* `chmod +x ~/install-d2.sh`

```bash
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

```

### Setup: Files

**/boot/firmware/config.txt** 

*(under `[all]`)*

```ini
# Required for Box64 + Wine on Raspberry Pi 5 (4KB page size)
kernel=kernel8.img

# Suppress rainbow/splash screen and allow full 1.6A USB power budget
disable_splash=1
usb_max_current_enable=1
```

**/boot/firmware/cmdline.txt** 

*(prepend to the existing single line, separated by a space)*

```text
video=HDMI-A-1:1024x600@60D quiet loglevel=3 logo.nologo vt.global_cursor_default=0
```

**/etc/systemd/system/getty@tty1.service.d/override.conf**

```ini
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin d2 --noclear %I $TERM

```

**/home/d2/.bash_profile**

```bash
if [ -z "${DISPLAY:-}" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx -- -nocursor >/home/d2/xorg.log 2>&1
fi

```

**/home/d2/.xinitrc** 

* `chmod +x /home/d2/.xinitrc`

```bash
#!/bin/bash
xset s off
xset -dpms
xset s noblank

# Run Diablo II fullscreen; shut down cleanly only on intentional game exit (code 0).
# If the game exhausts crash retries (non-zero), leave the Pi up for SSH diagnostics.
if /home/d2/launch-d2.sh; then
  sudo /sbin/poweroff
fi

```

**/home/d2/launch-d2.sh** 

* `chmod +x /home/d2/launch-d2.sh`

```bash
#!/bin/bash
export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
export WINEDLLOVERRIDES="ddraw=n,b"
export BOX64_DYNAREC_BIGBLOCK=1
export BOX64_DYNAREC_STRONGMEM=1
export BOX64_LOG=0

D2_DIR="$WINEPREFIX/drive_c/Diablo II"
CRASH_LOG="$HOME/d2-crash.log"
BACKOFF=2
MAX_BACKOFF=64
MIN_STABLE_SECS=60
MAX_CONSECUTIVE_CRASHES=6
CRASH_COUNT=0

cd "$D2_DIR" || exit 1

while true; do
  START_TS=$(date +%s)
  box64 wine "Diablo II.exe" -nofixaspect
  EXIT_CODE=$?
  ELAPSED=$(( $(date +%s) - START_TS ))

  if [ "$EXIT_CODE" -eq 0 ]; then
    echo "$(date -Is) Diablo II exited cleanly after ${ELAPSED}s." >> "$CRASH_LOG"
    exit 0
  fi

  if [ "$ELAPSED" -ge "$MIN_STABLE_SECS" ]; then
    BACKOFF=2
    CRASH_COUNT=0
  fi

  CRASH_COUNT=$(( CRASH_COUNT + 1 ))
  echo "$(date -Is) Crash #${CRASH_COUNT} (exit ${EXIT_CODE} after ${ELAPSED}s)." >> "$CRASH_LOG"

  if [ "$CRASH_COUNT" -ge "$MAX_CONSECUTIVE_CRASHES" ]; then
    echo "$(date -Is) Reached ${MAX_CONSECUTIVE_CRASHES} consecutive crashes; aborting restart loop." >> "$CRASH_LOG"
    exit "$EXIT_CODE"
  fi

  # Terminate any orphaned Wine processes before relaunching
  box64 wineserver -k 2>/dev/null || true
  echo "$(date -Is) Backing off ${BACKOFF}s before restart..." >> "$CRASH_LOG"
  sleep "$BACKOFF"

  BACKOFF=$(( BACKOFF * 2 ))
  if [ "$BACKOFF" -gt "$MAX_BACKOFF" ]; then
    BACKOFF="$MAX_BACKOFF"
  fi
done

```

**/home/d2/.wine-d2/drive_c/Diablo II/ddraw.ini**

```ini
[ddraw]
width=1024
height=600
fullscreen=true
windowed=false
; maintas=true preserves crisp 4:3 (800x600 pillarboxed); set false to stretch full 1024x600
maintas=true
boxing=false
renderer=opengl
vsync=true
maxfps=60
adjmouse=true
devmode=false
singlecpu=true
shader=Shaders\interpolation\catmull-rom-bilinear.glsl

```

**/etc/keyd/default.conf** 

* `sudo keyd reload`

```ini
[ids]
*

[main]
# Skill hotkeys (QWER / ASDF -> F1-F8)
q = f1
w = f2
e = f3
r = f4
a = f5
s = f6
d = f7
f = f8

# Core actions
space = leftalt
capslock = tab
z = i
x = c
v = t

# Hold or toggle normal typing mode (RightAlt + T)
rightalt = layer(meta_toggle)

[meta_toggle]
t = toggle(typing)

[typing]
# Standard QWERTY for character names; press RightAlt+T to return to D2 controls
rightalt = layer(meta_toggle)

```

### Setup: Auto-Patching

**/home/d2/update-console.sh**

* `chmod +x /home/d2/update-console.sh`

```bash
#!/bin/bash
set -euo pipefail

D2_DIR="$HOME/.wine-d2/drive_c/Diablo II"
VER_FILE="$HOME/.cnc-ddraw-version"

# Never patch while Diablo II is running
if pgrep -f "Diablo II.exe" >/dev/null 2>&1; then
  exit 0
fi

LATEST_TAG="$(curl -fsSL "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/latest" \
  | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')"
CURRENT_TAG="$(cat "$VER_FILE" 2>/dev/null || true)"

if [ -n "$LATEST_TAG" ] && [ "$LATEST_TAG" != "$CURRENT_TAG" ] && [ -d "$D2_DIR" ]; then
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  curl -fL -o "$TMP_DIR/cnc-ddraw.zip" \
    "https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip"
  cp -f "$D2_DIR/ddraw.dll" "$D2_DIR/ddraw.dll.bak" 2>/dev/null || true
  unzip -o "$TMP_DIR/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
  echo "$LATEST_TAG" > "$VER_FILE"
fi
```

**/etc/systemd/system/d2-updater.service**

```ini
[Unit]
Description=Diablo II Console cnc-ddraw Auto-Updater
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=d2
ExecStart=/home/d2/update-console.sh
```

**/etc/systemd/system/d2-updater.timer** 

* `sudo systemctl enable --now d2-updater.timer`

```ini
[Unit]
Description=Weekly check for cnc-ddraw updates

[Timer]
OnCalendar=weekly
Persistent=true
RandomizedDelaySec=1h

[Install]
WantedBy=timers.target
```