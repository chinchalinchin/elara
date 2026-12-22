#!/bin/bash
xset s off
xset -dpms
xset s noblank

# Run Diablo II fullscreen; shut down only on intentional game exit (code 0).
# If the game exhausts crash retries (non-zero), leave the Pi up for SSH diagnostics.
if /home/jasilynn/launch.sh; then
  sudo /sbin/poweroff
fi