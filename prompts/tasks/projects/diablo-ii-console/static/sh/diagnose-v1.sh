echo "=== CMDLINE ==="
cat /proc/cmdline

echo "=== DRM CONNECTORS ==="
for f in /sys/class/drm/card*-HDMI-*/status; do echo "$f: $(cat "$f")"; done

echo "=== SYSTEMD & SESSIONS ==="
systemctl get-default
systemctl is-active display-manager lightdm keyd getty@tty1 || true
loginctl list-sessions --no-pager

echo "=== DISPLAY / INPUT PROCESSES ==="
ps -eo user,pid,args | grep -E 'Xorg|wayland|labwc|wayfire|lightdm|openbox|lxsession|wf-panel|unclutter|keyd' | grep -v grep

echo "=== USB DEVICES ==="
lsusb

echo "=== KERNEL INPUT DEVICES ==="
grep -E 'Name=|Phys=|Handlers=' /proc/bus/input/devices

echo "=== X11 STATE (IF ACTIVE) ==="
DISPLAY=:0 xrandr --query 2>&1 || true
DISPLAY=:0 xinput list 2>&1 || true

echo "=== XSESSION ERRORS ==="
cat ~/.xsession-errors 2>&1 || true

echo "=== XORG LOGS ==="
ls -la /var/log/Xorg*.log ~/.local/share/xorg/Xorg*.log 2>&1 || true

echo "=== JOURNAL (keyd, lightdm, getty@tty1) ==="
journalctl -b -u keyd -u lightdm -u getty@tty1 --no-pager -n 100