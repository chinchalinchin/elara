export DISPLAY=:0
export XAUTHORITY="$(tr '\0' '\n' < "/proc/$(pgrep -u jasilynn -x Xorg)/cmdline" | awk '$0 == "-auth" { getline; print }')"
export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"

xset dpms force on
xset s off -dpms s noblank
box64 wineboot -u
box64 wineserver -w