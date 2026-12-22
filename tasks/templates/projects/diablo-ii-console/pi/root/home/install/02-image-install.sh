mkdir -p "$HOME/.d2-isos"
sudo mkdir -p /mnt/d2-install /mnt/d2-play /mnt/d2-cinematics

dd if=/dev/sr0 of="$HOME/.d2-isos/install.iso" bs=2048 status=progress
sudo eject /dev/sr0