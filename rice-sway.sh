#!/bin/bash

set -e

repo_dir="$(cd -- "$(dirname -- "$0")" && pwd)"

bash "$repo_dir/backup.sh"

echo "Updating system..."
sudo pacman -Syu --noconfirm

echo "Installing Arch packages..."
sudo pacman -S --needed --noconfirm \
    waybar rofi-wayland kitty thunar \
    starship zsh git base-devel zoxide \
    zsh-autosuggestions zsh-syntax-highlighting brightnessctl playerctl \
    mako swaylock swayidle grim slurp wl-clipboard \
    pulseaudio pavucontrol networkmanager gnome-calendar htop \
    fastfetch eza

echo "Installing yay (AUR helper)..."
if ! command -v yay >/dev/null 2>&1; then
    build_dir="$(mktemp -d)"
    trap 'rm -rf "$build_dir"' EXIT
    git clone https://aur.archlinux.org/yay.git "$build_dir/yay"
    (
        cd "$build_dir/yay"
        makepkg -si --noconfirm
    )
fi

echo "Installing SwayFX and touchpad gesture support from the AUR..."
yay -S --needed --noconfirm swayfx libinput-gestures

echo "Copying configs..."
mkdir -p "$HOME/.config/sway" "$HOME/.config/waybar" "$HOME/.config/rofi" \
    "$HOME/.config/kitty" "$HOME/.config/fastfetch" "$HOME/wallpapers"

cp -r "$repo_dir/sway/." "$HOME/.config/sway/"
cp -r "$repo_dir/waybar/." "$HOME/.config/waybar/"
cp -r "$repo_dir/rofi/." "$HOME/.config/rofi/"
cp -r "$repo_dir/kitty/." "$HOME/.config/kitty/"
cp "$repo_dir/fastfetch/config.jsonc" "$HOME/.config/fastfetch/config.jsonc"
cp "$repo_dir/.zshrc" "$HOME/.zshrc"
cp "$repo_dir/starship/starship-i3.toml" "$HOME/.config/starship.toml"
cp -r "$repo_dir/wallpapers/." "$HOME/wallpapers/"

echo "Setting up Zsh..."
chsh -s "$(command -v zsh)"

echo "Done! Log out and start Sway to apply the new setup."
