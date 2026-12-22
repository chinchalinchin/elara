
### Verified Runtime Behavior and Design Constraints

* **Diablo II 1.14d + `cnc-ddraw` Proxy Requirement:** Patch 1.14 removed standard DirectDraw support. Running 1.14d under `cnc-ddraw` requires three elements together:
    1. `ddraw.dll` + `Shaders/` from `cnc-ddraw.zip`.
    2. `Diablo II/winmm.dll` from `proxy-dlls.zip` (single-player only per `cnc-ddraw`'s `Diablo II/readme.txt`; do not connect to Battle.net with this proxy).
    3. `WINEDLLOVERRIDES="ddraw=n,b;winmm=n,b"` and registry key `HKCU\Software\Blizzard Entertainment\Diablo II\VideoConfig\Render = 0` (DirectDraw). If `D2VidTst.exe` runs without `cnc-ddraw`, it writes `Render = 1` (Direct3D), producing a blank/white screen or `Error 25`.
* **Launching `Game.exe` vs `Diablo II.exe`:** `Diablo II.exe` is a stub launcher that spawns `Game.exe` and exits immediately with status `1`. `launch.sh` invokes `Game.exe` directly so it stays in the foreground, returns exit code `0` on in-game quit, and only enters crash-retry backoff on genuine failures.
* **Shutdown and Crash Recovery:** Quitting Diablo II from the in-game menu returns exit code `0`, causing `.xinitrc` to run `sudo /sbin/poweroff` before AC power is cut via the toggle switch. If `Game.exe` crashes 6 consecutive times (each lasting under 60 seconds), `launch.sh` aborts with a non-zero exit code and `.xinitrc` leaves the Pi powered on for SSH inspection (`~/d2-crash.log` and `~/xorg.log`).
* **X11 Focus and Cursor:** No window manager runs on `:0`, so X11 defaults to `PointerRoot` focus (keyboard events go to the window under the pointer). `-- -nocursor` is omitted from `.bash_profile` so the pointer remains visible.
* **SSH Access to Live X11 (`:0`):** `startx` generates a per-boot authority file at `/tmp/serverauth.*` rather than using `~/.Xauthority`. Any SSH command interacting with `:0` must run as `jasilynn` with:

```bash
export DISPLAY=:0
export XAUTHORITY="$(tr '\0' '\n' < "/proc/$(pgrep -u jasilynn -x Xorg)/cmdline" | awk '$0 == "-auth" { getline; print }')"
```

* **CD-Free Playback:** Patch 1.14d runs without optical media when `d2char.mpq`, `d2data.mpq`, `d2music.mpq`, `d2sfx.mpq`, `d2speech.mpq`, `d2video.mpq`, and `Patch_D2.mpq` reside in `C:\Diablo II`.
* **Verified Software Baseline:** Debian 13.8 (Trixie, `aarch64`), Linux `6.18.65+rpt-rpi-v8` (`4096` byte page size), Mesa `26.2.8` (`Broadcom V3D 7.1.10.2`, OpenGL 3.1 / GLSL 1.40), Box64 `v0.4.5`, Kron4ek Wine `11.18` (`amd64-wow64`), X.Org `1.21.1.16`.

### Observed Maintenance Items on Current Device (`zappy`)

1. **Clear `degraded` systemd state from `keyd.service`:** 

Stopping `keyd` exited with status `15` (`Failed with result 'exit-code'`), and `/usr/local/lib/systemd/system/keyd.service`, `/usr/local/bin/keyd`, and `/etc/keyd/default.conf` remain on disk. Remove them and reset the unit state:

```bash
sudo rm -f /usr/local/lib/systemd/system/keyd.service /usr/local/bin/keyd /etc/keyd/default.conf
sudo systemctl daemon-reload
sudo systemctl reset-failed keyd.service
```


2. **Wine `fixme` log growth in `/home/jasilynn/xorg.log`:** 

`xorg.log` accumulates repeated `fixme:d3dkmt:NtGdiDdDDIOpenAdapterFromHdc: stub` lines during gameplay because `WINEDEBUG` is unset in `launch.sh`. Adding `export WINEDEBUG="-all"` to `launch.sh` suppresses this output if log size becomes an issue.

3. **Touchscreen USB connection:** 

Current USB enumeration lists only the Logitech receiver (`046d:c52b`); connect the ROADOM USB-A-to-Type-C touch cable to a Pi USB port if touch input is needed.
4. **Leftover setup files:** 

`/home/jasilynn/{install.sh,install-v2.sh,patch.sh,.bash_profile.bak,.xinitrc.bak}` and dangling Wine `dosdevices` symlinks (`d:`, `d::`, `h:`, `j:`, `k:`) remain from setup and can be removed without affecting runtime.