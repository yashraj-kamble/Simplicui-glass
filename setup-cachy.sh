#!/bin/bash

set -e  # Exit on any error

# ==========================
# Easy Package Management
# (Add or remove packages here)
# ==========================

DRIVERS=(
  linux-firmware
  xf86-video-intel
  vulkan-intel
  nvidia-utils
  nvidia-prime
  sof-firmware
  lm_sensors
)

DESKTOP_ENV=(
  waybar
  nwg-look
  walker
  waypaper
  alsa-utils
  brightnessctl
  nemo
  nemo-fileroller
  gloobus-preview
  swaybg
  bluez
  bluez-utils
  hyprpolkitagent
  nwg-displays
  swaync
  pavucontrol
  qt5-graphicaleffects
  ttf-droid
  ttf-meslo-nerd
  adwaita-fonts
  wl-clipboard
  imagemagick
  libnotify 
)

APPS=(
  paru
  zen-browser-bin
  localsend
  ghostty
  mousepad
  vlc
  ninja
  meson
  fastfetch
  grim
  slurp
  qt5-quickcontrols2
)

AUR_PACKAGES=(
  elephant-bin
  elephant-desktopapplications-bin
  elephant-files-bin
  elephant-clipboard-bin
  elephant-calc-bin
  elephant-websearch-bin
  elephant-runner-bin
  elephant-symbols-bin
  elephant-providerlist-bin
)

UNINSTALL_APPS=(
  greetd
  noctalia-greeter
  cachyos-zsh-config
  cachyos-micro-settings
  cachyos-hypr-noctalia
  cachyos-packageinstaller
  cachyos-hello
  kitty
  alacritty
  vim
  dolphin
  micro
  shelly
  btop
)

# ==========================
# Installation
# ==========================

echo "Updating system..."
sudo pacman -Syu --noconfirm --quiet --noprogressbar &> /dev/null
echo "System update completed"

echo "Installing drivers..."
sudo pacman -S --needed --noconfirm "${DRIVERS[@]}"
echo "Drivers installation completed"

echo "Installing desktop environment..."
sudo pacman -S --needed --noconfirm "${DESKTOP_ENV[@]}"
echo "Desktop environment installation completed"

echo "Installing apps..."
sudo pacman -S --needed --noconfirm "${APPS[@]}"
echo "Apps installation completed"

echo "Installing AUR Packages..."
paru -S --needed --noconfirm "${AUR_PACKAGES[@]}"
echo "AUR Packages installation completed"

echo "Uninstalling apps..."
for app in "${UNINSTALL_APPS[@]}"; do
    if pacman -Q "$app" &> /dev/null; then
        sudo pacman -Rns --noconfirm "$app"
        echo "Uninstalled $app"
    else
        echo "Skipping $app (not installed)"
    fi
done

echo "Copying config files..."
mkdir -p ~/.config/
cp -r -f ~/simplicui-glass/.config/* ~/.config/
mkdir -p ~/.themes/
cp -r -f ~/simplicui-glass/.themes/* ~/.themes/
cp -r -f ~/simplicui-glass/.bashrc ~/.bashrc
cp -r -f ~/simplicui-glass/.gtkrc-2.0 ~/.gtkrc-2.0
mkdir -p ~/.local/share/
cp -r -f ~/simplicui-glass/.local/share/* ~/.local/share/
mkdir -p ~/.local/bin/
cp -r -f ~/simplicui-glass/.local/bin/* ~/.local/bin/

mkdir -p ~/Documents/
cp -r -f ~/simplicui-glass/Documents/* ~/Documents/
echo "Config file copy completed"

echo "Copying root config files..."
sudo cp -r -f ~/simplicui-glass/etc/* /etc/
sudo cp -r -f ~/simplicui-glass/usr/share/* /usr/share/
echo "Root config file copy completed"

echo "Installing sddm..."
if ! command -v sddm &> /dev/null; then
    echo "sddm not found. Installing sddm..."
    sudo pacman -S --needed --noconfirm sddm
    sudo systemctl enable sddm
fi

echo "Copying sddm theme files..."
sudo cp -r -f ~/simplicui-glass/usr/lib/* /usr/lib/
echo "sddm theme files copy completed"

echo "Setting up user permissions..."
sudo plymouth-set-default-theme -R glass
sudo usermod -aG input "$USER"
sudo ln -sf /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/local/bin/hyprpolkitagent
systemctl --user daemon-reload
systemctl --user enable elephant.service elephant-clipboard-clear.service
sudo ufw allow 53317
chmod +x ~/.local/bin/clipboard-paste
systemctl --user enable --now elephant.service elephant-clipboard-clear.service
echo "Installation completed successfully!"


sudo cp -r -f ~/simplicui-glass/boot/* /boot/
sudo limine-enroll-config