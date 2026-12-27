#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -eq 0 ]]; then
  echo "Run this script as your normal user, not root." >&2
  exit 1
fi

echo "Installing necessary packages..."
sudo pacman -Syu --needed --noconfirm - <"$SCRIPT_DIR/pacman.txt"

echo "Installing packages from Flathub..."
flatpak remote-add --if-not-exists --user flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y --noninteractive flathub app.zen_browser.zen

echo "Configuring greetd with Noctalia greeter..."
sudo install -Dm 644 "$SCRIPT_DIR/greetd/config.toml" /etc/greetd/config.toml
sudo systemctl enable greetd.service

echo "Copying user configs to ~/.config..."
rsync -a "$SCRIPT_DIR/config/" ~/.config/

echo "Copying Arch Linux wallpapers..."
mkdir -p ~/Pictures/Wallpapers
cp /usr/share/backgrounds/archlinux/{landscape,lone,mountain,reflected,snow,svalbard}.jpg ~/Pictures/Wallpapers/

echo "Configuring environment variables..."
for line in EDITOR=nvim VISUAL=nvim QT_QPA_PLATFORMTHEME=gtk3; do
  grep -qxF "$line" /etc/environment || echo "$line" | sudo tee -a /etc/environment >/dev/null
done

echo "Finished. Ready to reboot."
read -r -p "Reboot now? [Y/n]: " reboot_prompt || reboot_prompt=""
if [[ "$reboot_prompt" =~ ^([yY][eE][sS]|[yY]|"")$ ]]; then
  echo "Rebooting in 3 seconds..."
  sleep 3
  sudo reboot
else
  echo "Reboot canceled."
fi
