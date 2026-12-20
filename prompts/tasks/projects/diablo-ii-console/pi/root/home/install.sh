#!/bin/bash
set -Eeuo pipefail

export PATH="$HOME/wine/bin:$PATH"
export WINEPREFIX="$HOME/.wine-d2"
MOUNT_POINT="/mnt"
D2_DIR="$WINEPREFIX/drive_c/Diablo II"
PATCH_URL="http://ftp.blizzard.com/pub/diablo2/patches/PC/D2Patch_114d.exe"
DDRAW_URL="https://github.com/FunkyFr3sh/cnc-ddraw/releases/latest/download/cnc-ddraw.zip"
LOG_DIR="/tmp/d2-install-logs"

CURRENT_STEP="preflight"
ERROR_REPORTED=0

mkdir -p "$LOG_DIR"

die() {
  ERROR_REPORTED=1
  printf '\n[ERROR] Step: %s\n[ERROR] %s\n' "$CURRENT_STEP" "$1" >&2
  exit "${2:-1}"
}

describe_exit() {
  local rc="$1"
  if [ "$rc" -gt 128 ] && [ "$rc" -lt 192 ]; then
    local sig_num=$(( rc - 128 ))
    local sig_name
    sig_name="$(kill -l "$sig_num" 2>/dev/null || echo "UNKNOWN")"
    printf 'SIG%s (signal %d)' "$sig_name" "$sig_num"
  else
    printf 'exit status %d' "$rc"
  fi
}

read_oom_kills() {
  awk '$1 == "oom_kill" { print $2; found = 1 } END { if (!found) print 0 }' /proc/vmstat 2>/dev/null || echo 0
}

read_mem_available() {
  awk '$1 == "MemAvailable:" { print $2, $3 }' /proc/meminfo 2>/dev/null || echo "unknown"
}

print_kernel_events() {
  local since_ts="$1"
  local out=""
  if command -v journalctl >/dev/null 2>&1; then
    out="$(journalctl -k --since "@${since_ts}" --no-pager -o short-iso 2>/dev/null | grep -v '^-- No entries --$' || true)"
  fi
  if [ -n "$out" ]; then
    printf '[ERROR] Kernel events since step start:\n%s\n' "$out" >&2
  else
    printf '[ERROR] Kernel events since step start: none\n' >&2
  fi
}

print_log_highlights() {
  local log_file="$1"
  local matches
  matches="$(grep -Ei '(^|[[:space:]])(err:|fatal|error|segv|sig[a-z]+|killed|abort|fault|exception|backtrace)' "$log_file" | tail -n 30 || true)"
  if [ -n "$matches" ]; then
    printf '[ERROR] Matched Wine/Box64 error lines:\n%s\n' "$matches" >&2
  fi
  printf '[ERROR] Last 25 lines of %s:\n' "$log_file" >&2
  tail -n 25 "$log_file" >&2 || true
}

trace_sigkill_sender() {
  local strace_log="$1"
  shift
  printf '[ERROR] OOM delta is 0; tracing signal/kill syscalls via strace...\n' >&2
  local trace_rc=0
  if env \
    WINEDEBUG="${WINEDEBUG:-err+all,+wineboot}" \
    BOX64_SHOWSEGV=1 \
    BOX64_SHOWBT=1 \
    strace -f -tt \
      -e trace=kill,tkill,tgkill,pidfd_send_signal,execve \
      -e signal=SIGKILL,SIGABRT,SIGBUS,SIGILL \
      -o "$strace_log" \
      box64 "$@" >/dev/null 2>&1; then
    trace_rc=0
  else
    trace_rc=$?
  fi
  printf '[ERROR] strace rerun result: %s (%s)\n' "$trace_rc" "$(describe_exit "$trace_rc")" >&2
  local sig_lines exec_lines
  sig_lines="$(grep -E 'kill\(|tkill\(|tgkill\(|pidfd_send_signal\(|--- SIG|\+\+\+ killed by' "$strace_log" | tail -n 40 || true)"
  exec_lines="$(grep -E 'execve\(' "$strace_log" | tail -n 15 || true)"
  if [ -n "$sig_lines" ]; then
    printf '[ERROR] strace signal/kill events:\n%s\n' "$sig_lines" >&2
  else
    printf '[ERROR] strace signal/kill events: none inside traced process tree\n' >&2
  fi
  if [ -n "$exec_lines" ]; then
    printf '[ERROR] Last execve calls:\n%s\n' "$exec_lines" >&2
  fi
  printf '[ERROR] Full strace log: %s\n' "$strace_log" >&2
}

on_err() {
  local line="$1"
  local cmd="$2"
  local rc="$3"
  if [ "$ERROR_REPORTED" -eq 1 ]; then
    exit "$rc"
  fi
  ERROR_REPORTED=1
  printf '\n[ERROR] Step: %s\n' "$CURRENT_STEP" >&2
  printf '[ERROR] Line %s failed: %s\n' "$line" "$cmd" >&2
  printf '[ERROR] Result: %s (%s)\n' "$rc" "$(describe_exit "$rc")" >&2
  exit "$rc"
}

trap 'on_err "$LINENO" "$BASH_COMMAND" "$?"' ERR

preflight_checks() {
  if [ "$(id -u)" -eq 0 ]; then
    die "Running as root (HOME=$HOME). Switch user: sudo -iu jasilynn"
  fi
  if ! command -v box64 >/dev/null 2>&1; then
    die "box64 not found in PATH ($PATH). Run ~/bootstrap.sh first."
  fi
  if [ ! -x "$HOME/wine/bin/wine" ]; then
    die "Wine binary missing at $HOME/wine/bin/wine. Run ~/bootstrap.sh first."
  fi
  if [ -z "${DISPLAY:-}" ]; then
    die "DISPLAY is unset. Export DISPLAY=:0 and XAUTHORITY before running install.sh."
  fi
  if ! xset q >/dev/null 2>&1; then
    local xorg_pid xorg_auth=""
    xorg_pid="$(pgrep -u "$(id -un)" -x Xorg | head -n 1 || true)"
    if [ -n "$xorg_pid" ] && [ -r "/proc/${xorg_pid}/cmdline" ]; then
      xorg_auth="$(tr '\0' '\n' < "/proc/${xorg_pid}/cmdline" | awk '$0 == "-auth" { getline; print }')"
    fi
    if [ -n "$xorg_auth" ]; then
      die "Cannot open X display '$DISPLAY'. Run: export XAUTHORITY=\"$xorg_auth\""
    fi
    die "Cannot open X display '$DISPLAY' (no Xorg process for $(id -un))."
  fi
  for p in "$WINEPREFIX" "$D2_DIR"; do
    if [ -e "$p" ] && [ ! -w "$p" ]; then
      die "$p is not writable by $(id -un). Fix: sudo chown -R $(id -un):$(id -gn) \"$WINEPREFIX\""
    fi
  done
}

mount_cd() {
  if [ ! -b /dev/sr0 ]; then
    die "Optical drive /dev/sr0 not found. Check USB DVD drive connection."
  fi
  sudo umount "$MOUNT_POINT" 2>/dev/null || true
  if ! sudo mount -o ro /dev/sr0 "$MOUNT_POINT"; then
    die "Failed to mount /dev/sr0 at $MOUNT_POINT. Verify disc is inserted and readable."
  fi
}

run_wine() {
  local label="$1"
  shift
  local log_file="${LOG_DIR}/${label}.log"
  local strace_log="${LOG_DIR}/${label}.strace"
  local start_ts oom_before oom_after oom_delta rc=0
  local statuses=()

  start_ts="$(date +%s)"
  oom_before="$(read_oom_kills)"

  if env \
    WINEDEBUG="${WINEDEBUG:-err+all,+wineboot}" \
    BOX64_SHOWSEGV=1 \
    BOX64_SHOWBT=1 \
    box64 "$@" 2>&1 | tee "$log_file"; then
    rc=0
  else
    statuses=("${PIPESTATUS[@]}")
    rc="${statuses[0]:-1}"
    if [ "$rc" -eq 0 ]; then
      rc="${statuses[1]:-1}"
    fi
  fi

  if [ "$rc" -ne 0 ]; then
    oom_after="$(read_oom_kills)"
    oom_delta=$(( oom_after - oom_before ))
    ERROR_REPORTED=1
    printf '\n[ERROR] Step: %s\n' "$CURRENT_STEP" >&2
    printf '[ERROR] Command: box64 %s\n' "$*" >&2
    printf '[ERROR] Result: %d (%s)\n' "$rc" "$(describe_exit "$rc")" >&2
    printf '[ERROR] Memory: MemAvailable=%s, oom_kill_delta=%d\n' "$(read_mem_available)" "$oom_delta" >&2
    print_log_highlights "$log_file"
    print_kernel_events "$start_ts"
    if [ "$rc" -eq 137 ] && [ "$oom_delta" -eq 0 ] && [ "$label" = "wineboot" ] && command -v strace >/dev/null 2>&1; then
      trace_sigkill_sender "$strace_log" "$@"
    fi
    printf '[ERROR] Full log: %s\n' "$log_file" >&2
    exit "$rc"
  fi
}

preflight_checks

CURRENT_STEP="[1/4] wineboot"
echo "==> [1/4] Initializing Wine prefix and configuring CD-ROM drive (D:)..."
run_wine "wineboot" wineboot -u
mkdir -p "$WINEPREFIX/dosdevices"
ln -sfn "$MOUNT_POINT" "$WINEPREFIX/dosdevices/d:"
ln -sfn /dev/sr0 "$WINEPREFIX/dosdevices/d::"

CURRENT_STEP="[1/4] setup.exe"
read -rp "Insert Diablo II INSTALL DISC into the DVD drive and press Enter..."
mount_cd
echo "==> Launching Diablo II v1.0 installer (install to C:\\Diablo II; choose Full Install)."
echo "    Note: If prompted to swap discs mid-install, switch to a second terminal/SSH session,"
echo "    run 'sudo umount /mnt', swap the disc, then run 'sudo mount -o ro /dev/sr0 /mnt'."
run_wine "setup" wine "$MOUNT_POINT/setup.exe"

# Normalize install path if WoW64 Wine defaulted to Program Files (x86)
if [ ! -d "$D2_DIR" ] && [ -d "$WINEPREFIX/drive_c/Program Files (x86)/Diablo II" ]; then
  ln -s "$WINEPREFIX/drive_c/Program Files (x86)/Diablo II" "$D2_DIR"
fi
if [ ! -d "$D2_DIR" ]; then
  die "Could not locate Diablo II installation directory at $D2_DIR."
fi

CURRENT_STEP="[2/4] D2Patch_114d.exe"
echo "==> [2/4] Downloading and applying official Diablo II Patch 1.14d..."
curl -fL -o /tmp/D2Patch_114d.exe "$PATCH_URL"
run_wine "patch-114d" wine /tmp/D2Patch_114d.exe
rm -f /tmp/D2Patch_114d.exe

CURRENT_STEP="[3/4] copy .mpq"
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

CURRENT_STEP="[4/4] cnc-ddraw"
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