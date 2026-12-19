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
