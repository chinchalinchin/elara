sudo systemctl set-default multi-user.target
sudo systemctl disable --now lightdm.service 2>/dev/null || tr