cd "$WINEPREFIX/drive_c/Diablo II"
WINEDLLOVERRIDES="ddraw=n,b;winmm=n,b" \
  BOX64_DYNAREC_BIGBLOCK=1 \
  BOX64_DYNAREC_STRONGMEM=1 \
  BOX64_LOG=0 \
  box64 wine "Game.exe" -nofixaspect
echo "GAME_EXIT_CODE=$?"