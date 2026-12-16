# Task: Diablo II Console

## Goal

A portable console that exclusively plays Diablo II.

**Constraints**

- No moving CD ROM. Files should be flashed/copied to the Pi itself.
- Boots to the Diablo II game menu without user input. 
- Premapped, but configurable key bindings.

**Nice-to-Haves**

- A switch that powers on the screen and console together and immediately starts the boot process.

**Task**

- Develop a plan for constructing this console. Layout the console design. Include all files and steps. What else is needed to complete the setup?
- need a suitable keyboard and mouse.

## Parts

- Junction Box ABS Plastic Dustproof Waterproof IP65 Electrical Boxes Hinged Shell Outdoor Universal Project Enclosure 8.7 x 6.7 x 4.3 inch (220x170x110 mm)
- ROADOM 10.1" Touchscreen Monitor, 1024x600 IPS Raspberry Pi Screen, HDMI
- Belkin 6-Outlet Power Cube w/ 3 AC Outlets, 3 USB-A Ports, & 5ft Sturdy Extension Cord - Convenient Compact Cube for Home, Office, Travel, Desktop, & Phone Charger - 4.5 Amps
- Panel Mount USB A 3.0 Extension Panel Mount Cable 5Gbps 1 ft 2pcs
- RasTech for Raspberry Pi 5 GaN PD 27W Power Supply 5.1V 5A USB-C Pi 5 Power Adapter for Raspberry Pi 5 16GB/8GB/4GB/2GB
- Raspberry Pi 5 Kit 4GB RAM with Pi 5 Case,Active Cooler,Screwdrive and Pi 5 4GB Board Included
- Diablo 2: Version 1.0 PC Action game Free internet games on battle.net Year 2000 compliant Rated: M Windows 2000/95/98/NT 4.0 CD ROMs
- Slim Portable DVD Writer, Model GP55EX70, 5V, 1.6A
- Tools, screws, epoxy, etc.`

## Setup

### Prerequisites

**x11**

```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y xserver-xorg xinit x11-xserver-utils unclutter alsa-utils pipewire pipewire-alsa git cmake build-essential curl unzip p7zip-full
```

**box64**

```bash
git clone https://github.com/ptitSeb/box64.git
cd box64 && mkdir build && cd build
cmake .. -DRPI5ARM64=1 -DCMAKE_BUILD_TYPE=RelWithDebInfo
make -j4 && sudo make install && sudo systemctl restart systemd-binfmt
cd ~
```

**wine**

```bash
mkdir -p ~/wine && cd ~/wine
curl -L -o wine.tar.xz "https://github.com/Kron4ek/Wine-Builds/releases/download/11.18/wine-11.18-amd64-wow64.tar.xz"
tar -xf wine.tar.xz --strip-components=1
rm wine.tar.xz
echo 'export PATH="$HOME/wine/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### Installation

```bash
sudo mount /dev/sr0 /mnt
WINEPREFIX=~/.wine-d2 box64 wine /mnt/setup.exe
```

- Download 1.14d patch

```bash
WINEPREFIX=~/.wine-d2 box64 wine D2Patch_114d.exe
```

```bash
cp /mnt/**.mpq /home/d2/.wine-d2/drive_c/Diablo II/
```

Download the latest `cnc-ddraw` release zip from GitHub (`FunkyFr3sh/cnc-ddraw`), and extract `ddraw.dll` and `Shaders/` into `/home/d2/.wine-d2/drive_c/Diablo II/`. cnc-ddraw replaces Diablo II's legacy DirectDraw renderer with OpenGL so 640×480 scales onto 1024×600 display without black-screen bugs.

**keyd**

```bash
git clone https://github.com/rvaiya/keyd.git
cd keyd && make && sudo make install
sudo systemctl enable --now keyd
```

### Files

**/boot/firmware/config.txt**

```text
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

```toml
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

**/home/d2/launch-d2.sh8*

```bash
#!/bin/bash
export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
export WINEDLLOVERRIDES="ddraw=n,b"
export BOX64_DYNAREC_BIGBLOCK=1
export BOX64_DYNAREC_STRONGMEM=1
export BOX64_LOG=0

cd "$WINEPREFIX/drive_c/Diablo II" || exit 1
box64 wine "Diablo II.exe" -nofixaspect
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