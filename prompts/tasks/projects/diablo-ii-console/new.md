# Task: Diablo II Console

## Goal

A portable console that exclusively plays Diablo II.

**Description**

* Junction box sits on its 6.7' x 4.3 base so that its 8.7' dimension is normal to the surface on which it is sitting.
* Inset will be cut from top of junction for the Touchscreen Monitor stand. The stand will then be epoxied and sealed into the area. Monitor will be angled parallel to the 8.7' dimension. Junction box door will open normal to the plane of the screen surface.
* Junction box cover will have a custom decal of the Diablo II cover applied to it by a local print shop.

**Constraints**

* CD-ROM is for loading the game only. Files should be flashed/copied to the Pi storage itself.
* Upon powering on, boots to the Diablo II game menu without user input.
* Premapped, but configurable key bindings.
* Switch should control power to everything: screen and Pi.

**Nice-to-Haves**

* If Diablo II crashes, it should automatically attempt to restart. If it fails again, it should exponentially back off.
* Device should auto-patch itself.

**Guidelines**

* Assume infinite supply of whatever screw, bolt or wire is required. However, state the exact specifications of any such part assumed to be in the [inventory](https://www.google.com/search?q=%23parts-inventory).
* Complete any TODOs encountered in the document.

**Output**

This document, with the necessary adjustments.

## Parts

**Legend**

* `[!]`: Needed
* `[x]`: Acquired

### Parts: Inventory

* [x] Junction Box ABS Plastic Dustproof Waterproof IP65 Electrical Boxes Hinged Shell Outdoor Universal Project Enclosure 8.7 x 6.7 x 4.3 inch (220x170x110 mm)
* [x] ROADOM 10.1" Touchscreen Monitor, 1024x600 IPS Raspberry Pi Screen, HDMI
* [x] Belkin 6-Outlet Power Cube w/ 3 AC Outlets, 3 USB-A Ports, & 5ft Sturdy Extension Cord - Convenient Compact Cube for Home, Office, Travel, Desktop, & Phone Charger - 4.5 Amps
* [x] Panel Mount USB A 3.0 Extension Panel Mount Cable 5Gbps 1 ft 2pcs
* [x] RasTech for Raspberry Pi 5 GaN PD 27W Power Supply 5.1V 5A USB-C Pi 5 Power Adapter for Raspberry Pi 5 16GB/8GB/4GB/2GB
* [x] Raspberry Pi 5 Kit 4GB RAM with Pi 5 Case,Active Cooler,Screwdrive and Pi 5 4GB Board Included
* [x] Diablo 2: Version 1.0 PC Action game Free internet games on battle.net Year 2000 compliant Rated: M Windows 2000/95/98/NT 4.0 CD ROMs
* [x] Slim Portable DVD Writer, Model GP55EX70, 5V, 1.6A
* [x] Gardner Bender 10 amps Toggle Switch Silver 1 pk
* [x] Jandorf 15 amps 125 V Black Outlet 1 pk
* [x] Tools, screws, epoxy, jumper wires, etc.
* Wire (AC splice leads if extension is required): 16 AWG stranded copper, 600V rated (Black/Hot, White/Neutral, Green/Ground)
* Mounting screws/bolts (Pi 5 case/board to enclosure): M2.5 x 6mm pan-head machine screws, M2.5 x 6mm standoffs, and M2.5 nuts
* Mounting screws/bolts (panel-mount USB A 3.0 extensions): M3 x 10mm pan-head machine screws and M3 nuts



## Diagram

```text
OUTSIDE ENCLOSURE          |  INSIDE ENCLOSURE (ABS BOX)
                           |
  [Wall Plug]              |     ┌─── Green (Ground) ────[Splice]────┐
  (NEMA 5-15P)             |     │                                   │
       │                   |     ├─── White (Neutral) ───[Splice]────┤
       │ (Outer Jacket)    |     │                                   ▼
       └──────────► [Cord Grip]──┤                              [Belkin Cube]
                    (7/8" hole)  │                               ├─► AC1: Pi 5 PSU (27W)
                                 └─── Black (Hot)                └─► AC2: Screen PSU (15W)
                                         │                           ▲
                                     [Splice]                        │
                                         │                           │
                          [Toggle Switch] (1/2" hole)                │
                          (125V AC SPST)                             │
                                         │                           │
                                     [Splice]────────────────────────┘

```

```mermaid
flowchart LR
    subgraph OUTSIDE["Outside Enclosure"]
        PLUG["Wall Plug<br/>(NEMA 5-15P)"]
        SCREEN["ROADOM 10.1 in Touchscreen Monitor<br/>(1024x600 IPS, HDMI)"]
        USB_EXT["External USB Devices<br/>(Panel Mount Ports x2)"]
    end

    subgraph INSIDE["Inside Enclosure (ABS Box)"]
        GRIP["Cord Grip<br/>(7/8 in hole)"]
        SP_G["Splice (Ground)"]
        SP_N["Splice (Neutral)"]
        SP_H1["Splice (Hot In)"]
        SW["Toggle Switch<br/>(1/2 in hole, 125V AC SPST, 10A)"]
        SP_H2["Splice (Switched Hot)"]
        CUBE["Belkin 6-Outlet Power Cube"]
        PSU_PI["AC1: RasTech Pi 5 PSU<br/>(27W, 5.1V 5A USB-C)"]
        PSU_SCR["AC2: Screen PSU<br/>(15W)"]
        PI["Raspberry Pi 5 (4GB)<br/>+ Active Cooler"]
        PUSB["Panel Mount USB A 3.0<br/>Extensions (1 ft x2)"]
    end

    PLUG -->|"Outer Jacket (120V AC)"| GRIP
    GRIP -->|"Green (Ground)"| SP_G --> CUBE
    GRIP -->|"White (Neutral)"| SP_N --> CUBE
    GRIP -->|"Black (Hot)"| SP_H1 --> SW --> SP_H2 --> CUBE

    CUBE -->|"AC1"| PSU_PI
    CUBE -->|"AC2"| PSU_SCR

    PSU_PI -->|"5.1V 5A USB-C"| PI
    PSU_SCR -->|"5V DC Power"| SCREEN
    PI -->|"HDMI (Video + Audio)"| SCREEN
    PI <-->|"USB (Touch)"| SCREEN
    PI <-->|"USB 3.0 (x2)"| PUSB <--> USB_EXT

```

## Setup

### Setup: OS

* **Raspberry Pi OS Lite (64-bit)**

**Step 1: Flash the OS Image**

1. Download **Raspberry Pi Imager**: [raspberrypi.com/software](https://raspberrypi.com/software).
2. Insert a microSD card (Class 10 A1/A2, 32GB+ recommended) into card reader and launch Imager.
3. Walk through Imager 2.0's sidebar wizard.

* **Device:** Select **Raspberry Pi 5**.
* **OS:** Select **Raspberry Pi OS (other)** → **Raspberry Pi OS Lite (64-bit)**.
* **Storage:** Select your microSD card.
* **Customisation:** Configure these so the Pi joins your network automatically on first boot:
* **Hostname:** e.g., `d2console` (reachable on your LAN as `d2console.local`).
* **Localisation:** Pick your capital city (sets timezone, keyboard layout, and Wi-Fi regulatory domain automatically).
* **User:** Create username `d2` and a password (there's no default `pi` user).
* **Wi-Fi:** Enter your Wi-Fi SSID and password.
* **Remote access:** Toggle **Enable SSH** on (password or public-key auth).
* **Raspberry Pi Connect:** Skip (not needed for a local console).

4. Click **Write**, let the write and verification finish, and eject the card.

**Step 2: Switch to the 4KB Kernel Before First Boot**

* open `config.txt` on the `bootfs` partition, and append under `[all]`:

```ini
kernel=kernel8.img

```

This switches the Pi 5 from its default 16KB page-size kernel to the 4KB 64-bit kernel needed for Wine and Box64.

**Step 3: First Boot & Verification**

1. Insert the microSD card into the Pi 5's bottom slot and connect RasTech 27W USB-C power supply.
2. Wait 1–2 minutes for first-boot initialization to complete.
3. Connect over SSH from your PC:

```bash
ssh d2@d2console.local

```

* If `.local` doesn't resolve, look up the Pi's IP in router's connected devices list and run `ssh d2@<IP>`.

4. Confirm architecture, 4KB page size, and internet access, then update the base system:

```bash
uname -a                  # Should show aarch64 and kernel 6.18
getconf PAGESIZE          # Must print 4096 (not 16384)
ping -c 3 1.1.1.1         # Confirms internet connectivity
sudo apt update && sudo apt full-upgrade -y

```

* If `getconf PAGESIZE` still prints `16384`, verify `kernel=kernel8.img` sits under `[all]` in `/boot/firmware/config.txt`, run `sudo apt install --reinstall linux-image-rpi-v8`, and reboot.*

**Alternative**

The Pi 5 bootloader has a built-in **Network Installer**: insert a blank microSD card, plug in an **Ethernet cable** (Wi-Fi isn't supported in the bootloader), attach a wired keyboard and your ROADOM monitor, power on, and hold **Shift** when prompted to launch Raspberry Pi Imager directly on the Pi.

### Setup: Prerequisities

* Raspberry Pi OS Lite (64-bit) booted on the Pi 5 with `getconf PAGESIZE` returning `4096`, active network connectivity, and SSH access as user `d2`.
* ROADOM 10.1" Touchscreen Monitor connected via HDMI and USB touch.
* Slim Portable DVD Writer (`GP55EX70`) connected via USB for the Diablo II installation step only.
* Original Diablo II v1.0 CD-ROMs (Install, Play, and Cinematics discs) and CD key.

### Setup: Libraries

Save as `/home/d2/bootstrap.sh`, make executable (`chmod +x /home/d2/bootstrap.sh`), and run (`/home/d2/bootstrap.sh`).

```bash
#!/bin/bash
set -euo pipefail

# x11 + audio + build tools + unattended-upgrades (auto-patching)
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y \
  xserver-xorg xinit x11-xserver-utils unclutter \
  alsa-utils pipewire pipewire-alsa \
  git cmake build-essential curl unzip p7zip-full \
  unattended-upgrades

# box64
git clone https://github.com/ptitSeb/box64.git ~/box64
cd ~/box64 && mkdir -p build && cd build
cmake .. -DRPI5ARM64=1 -DCMAKE_BUILD_TYPE=RelWithDebInfo
make -j4 && sudo make install && sudo systemctl restart systemd-binfmt
cd ~

# wine
mkdir -p ~/wine && cd ~/wine
curl -fL -o wine.tar.xz "https://github.com/Kron4ek/Wine-Builds/releases/download/11.18/wine-11.18-amd64-wow64.tar.xz"
tar -xf wine.tar.xz --strip-components=1
rm -f wine.tar.xz
if ! grep -q 'export PATH="$HOME/wine/bin:$PATH"' ~/.bashrc; then
  echo 'export PATH="$HOME/wine/bin:$PATH"' >> ~/.bashrc
fi
export PATH="$HOME/wine/bin:$PATH"
cd ~

# keyd
git clone https://github.com/rvaiya/keyd.git ~/keyd
cd ~/keyd && make && sudo make install
sudo systemctl enable --now keyd
cd ~

# Allow clean shutdown from .xinitrc without password prompt
echo 'd2 ALL=(ALL) NOPASSWD: /sbin/poweroff' | sudo tee /etc/sudoers.d/d2-poweroff >/dev/null
sudo chmod 0440 /etc/sudoers.d/d2-poweroff

# Enable automatic OS security patching
sudo tee /etc/apt/apt.conf.d/20auto-upgrades >/dev/null <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF

```

### Setup: Diablo II Installation

Save as `/home/d2/install-d2.sh`, make executable (`chmod +x /home/d2/install-d2.sh`), and execute inside X11 (e.g., `startx /home/d2/install-d2.sh` or via `ssh -X`). The script mounts the CD-ROM to run `setup.exe`, downloads and applies Blizzard's official Classic Diablo II 1.14d patch (`[http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe](http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe)`), copies the `.mpq` files from the discs into `/home/d2/.wine-d2/drive_c/Diablo II/` for No-CD operation, and downloads/extracts `ddraw.dll` and `Shaders/` from the latest `FunkyFr3sh/cnc-ddraw` GitHub release (`[https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip](https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip)`) so 640×480 scales onto the 1024×600 display via OpenGL without black-screen bugs.

```bash
#!/bin/bash
set -euo pipefail

export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
D2_DIR="$WINEPREFIX/drive_c/Diablo II"
PATCH_URL="http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe"
DDRAW_URL="https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip"

# 1. Mount drive and install (install to C:\Diablo II)
sudo umount /mnt 2>/dev/null || true
read -rp "Insert Diablo II Install Disc and press Enter..."
sudo mount /dev/sr0 /mnt
box64 wine /mnt/setup.exe

# 2. Download and install 1.14d patch
curl -fL -o /tmp/D2Patch_114d.exe "$PATCH_URL"
box64 wine /tmp/D2Patch_114d.exe
rm -f /tmp/D2Patch_114d.exe

# 3. Copy Diablo II .mpq files from Play and Cinematics discs for No-CD playback
for disc in "Play Disc" "Cinematics Disc"; do
  sudo umount /mnt 2>/dev/null || true
  read -rp "Insert Diablo II ${disc} and press Enter..."
  sudo mount /dev/sr0 /mnt
  find /mnt -maxdepth 2 -iname '*.mpq' -exec cp -vn {} "$D2_DIR/" \;
done
sudo umount /mnt 2>/dev/null || true

# 4. Download and extract latest cnc-ddraw (ddraw.dll and Shaders/)
TMP_DIR="$(mktemp -d)"
curl -fL -o "$TMP_DIR/cnc-ddraw.zip" "$DDRAW_URL"
unzip -o "$TMP_DIR/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
rm -rf "$TMP_DIR"

# Record installed cnc-ddraw release tag for auto-patching
curl -fsSL "https://api.github.com/repos/FunkyFr3sh/cnc-ddraw/releases/latest" \
  | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' \
  > "$HOME/.cnc-ddraw-version" || true

```

### Setup: Files

**/boot/firmware/config.txt**

```conf
# Required for Box64 + Wine on Raspberry Pi 5
kernel=kernel8.img

# ROADOM 10.1" 1024x600 IPS HDMI timing + audio
hdmi_force_hotplug=1
hdmi_group=2
hdmi_mode=87
hdmi_cvt=1024 600 60 6 0 0 0
hdmi_drive=2
disable_splash=1

```

**/etc/systemd/system/getty@tty1.service.d/override.conf**

```conf
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin d2 --noclear %I $TERM

```

**/home/d2/.bash_profile**

```bash
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx -- -nocursor >/home/d2/xorg.log 2>&1
fi

```

**/home/d2/.xinitrc**

```bash
#!/bin/bash
xset s off
xset -dpms
xset s noblank

# Run Diablo II fullscreen
/home/d2/launch-d2.sh

# Clean shutdown once you exit Diablo II
sudo /sbin/poweroff

```

**/home/d2/launch-d2.sh**

```bash
#!/bin/bash
export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
export WINEDLLOVERRIDES="ddraw=n,b"
export BOX64_DYNAREC_BIGBLOCK=1
export BOX64_DYNAREC_STRONGMEM=1
export BOX64_LOG=0

cd "$WINEPREFIX/drive_c/Diablo II" || exit 1

BACKOFF=2
MAX_BACKOFF=64
MIN_STABLE_SECS=60
MAX_FAILURES=6
FAILURES=0

while true; do
  START_TS=$(date +%s)
  box64 wine "Diablo II.exe" -nofixaspect
  EXIT_CODE=$?
  ELAPSED=$(( $(date +%s) - START_TS ))

  if [ "$EXIT_CODE" -eq 0 ]; then
    exit 0
  fi

  if [ "$ELAPSED" -ge "$MIN_STABLE_SECS" ]; then
    BACKOFF=2
    FAILURES=0
  fi

  FAILURES=$(( FAILURES + 1 ))
  if [ "$FAILURES" -ge "$MAX_FAILURES" ]; then
    exit "$EXIT_CODE"
  fi

  box64 wineserver -k 2>/dev/null || true
  sleep "$BACKOFF"
  BACKOFF=$(( BACKOFF * 2 ))
  if [ "$BACKOFF" -gt "$MAX_BACKOFF" ]; then
    BACKOFF="$MAX_BACKOFF"
  fi
done

```

**/home/d2/.wine-d2/drive_c/'Diablo II'/ddraw.ini**

```toml
[ddraw]
width=1024
height=600
fullscreen=true
windowed=false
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

```conf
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

**/home/d2/auto-patch.sh**

```bash
#!/bin/bash
set -euo pipefail

D2_DIR="$HOME/.wine-d2/drive_c/Diablo II"
VER_FILE="$HOME/.cnc-ddraw-version"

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
  unzip -o "$TMP_DIR/cnc-ddraw.zip" "ddraw.dll" "Shaders/*" -d "$D2_DIR/"
  echo "$LATEST_TAG" > "$VER_FILE"
fi

```

**/etc/systemd/system/d2-autopatch.service**

```conf
[Unit]
Description=Diablo II Console Auto-Patch (cnc-ddraw)
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
User=d2
ExecStart=/home/d2/auto-patch.sh

```

**/etc/systemd/system/d2-autopatch.timer**

```conf
[Unit]
Description=Weekly Diablo II Console Auto-Patch Timer

[Timer]
OnCalendar=weekly
Persistent=true

[Install]
WantedBy=timers.target

```