root@zappy:/home/jasilynn# cat diagnose-ii.sh
echo "=== HDMI EDID BYTE COUNTS (0 = NO MONITOR PHYSICALLY DETECTED) ==="
wc -c /sys/class/drm/card1-HDMI-A-1/edid /sys/class/drm/card1-HDMI-A-2/edid

echo "=== WAYLAND OUTPUT LAYOUT ==="
SOCK="$(basename "$(ls /run/user/1000/wayland-[0-9] 2>/dev/null | head -n 1)")"
echo "WAYLAND_DISPLAY=$SOCK"
sudo -u jasilynn XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY="$SOCK" wlr-randr 2>&1 || true

echo "=== JASILYNN XSESSION ERRORS ==="
cat /home/jasilynn/.xsession-errors 2>&1 || true

echo "=== LIBINPUT DEVICES (IF INSTALLED) ==="
command -v libinput >/dev/null && libinput list-devices || echo "libinput-tools not installed"

echo "=== MOVE K400 TOUCHPAD AND PRESS KEYS FOR 5 SECONDS ==="
(bytes=$(timeout 5 cat /dev/input/event6 | wc -c); echo "event6 (keyd virtual kbd) bytes: $bytes") &
(bytes=$(timeout 5 cat /dev/input/event7 | wc -c); echo "event7 (keyd virtual ptr) bytes: $bytes") &
wait