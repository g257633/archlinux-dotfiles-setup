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
sudo systemctl set-default graphical.target

echo "Copying user configs to ~/.config..."
mkdir -p ~/.config
rsync -a "$SCRIPT_DIR/config/" ~/.config/

echo "Installing Ghostty shader..."
mkdir -p ~/.config/ghostty/shaders
SHADER_DIR=$(mktemp -d)
trap 'rm -rf "$SHADER_DIR"' EXIT
git clone --depth 1 https://github.com/hackr-sh/ghostty-shaders "$SHADER_DIR/ghostty-shaders"
cp "$SHADER_DIR/ghostty-shaders/bloom.glsl" ~/.config/ghostty/shaders/

echo "Copying Arch Linux wallpapers..."
mkdir -p ~/Pictures/Wallpapers
cp /usr/share/backgrounds/archlinux/{landscape,lone,mountain,reflected,snow,svalbard}.jpg ~/Pictures/Wallpapers/

echo "Configuring environment variables..."
while IFS= read -r line; do
  grep -qxF "$line" /etc/environment || echo "$line" | sudo tee -a /etc/environment >/dev/null
done <<'EOF'
EDITOR=nvim
VISUAL=nvim
QT_QPA_PLATFORMTHEME=gtk3
EOF

echo "Finished. Ready to reboot."
read -r -p "Reboot now? [Y/n]: " reboot_prompt || reboot_prompt=""
if [[ "$reboot_prompt" =~ ^([yY][eE][sS]|[yY]|"")$ ]]; then
  echo "Rebooting in 3 seconds..."
  sleep 3
  sudo reboot
else
  echo "Reboot canceled."
fi
