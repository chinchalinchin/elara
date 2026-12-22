ln -sfn /mnt/d2-install "$WINEPREFIX/dosdevices/d:"
ln -sfn "$HOME/.d2-isos/install.iso" "$WINEPREFIX/dosdevices/d::"
cd "$HOME"
box64 wine 'D:\setup.exe'