#!/bin/bash

echo "Updating system..."
sudo pacman -Syu --noconfirm --quiet --noprogressbar &> /dev/null
echo "System update completed"


echo "Inatalling drivers..."
sudo pacman -S linux-firmware xf86-video-intel vulkan-intel mesa nvidia-dkms nvidia-utils nvidia-prime sof-firmware lm_sensors
echo "Drivers installation completed"

echo "Inatalling desktop enveronment..."
sudo pacman -S refind sddm hyprland cinnamon waybar nwg-dock-hyprland nwg-look alsa-utils brightnessctl rofi  nemo nemo-fileroller  hyprpaper bluez bluez-utils  blueman hyprpolkitagent  nwg-displays swaync pavucontrol 
echo "Hyprland & cinnamon installation completed"

echo "Inatalling apps..."
sudo pacman -S ghostty vlc ninja meson fastfetch mousepad gthumb grim slurp
echo "Apps installation completed"


echo "Installing paru..."
git clone https://aur.archlinux.org/paru.git
cd paru
makepkg -si
cd .. 
rm -rf paru


echo "paru installation completed"
paru -S wlogout waypaper zen-browser-bin localsend-bin  sddm-theme-mountain-git 
echo "AUR Packege installation completed"

echo "Coping config file..."
mkdir -p ~/.config/
cp -r -f ~/simplicui/.config/* ~/.config/
mkdir -p ~/.themes/
cp -r -f ~/simplicui/.themes/* ~/.themes/
cp -r -f ~/simplicui/.bashrc ~/.bashrc
mkdir -p ~/.local/share/
cp -r -f ~/simplicui/.local/share/* ~/.local/share/
mkdir -p ~/.local/bin/
cp -r -f ~/simplicui/.local/bin/* ~/.local/bin/
cp -r -f ~/simplicui/.zen/config.Default\ \(release\)/* ~/.zen/*.Default\ \(release\)/
mkdir -p ~/Documents/
cp -r -f ~/simplicui/Documents/* ~/Documents/

sudo cp -r -f ~/simplicui/etc/* /etc/

sudo cp -r -f ~/simplicui/usr/lib/* /usr/lib/
sudo cp -r -f ~/simplicui/usr/share/* /usr/share/
echo "Copy config file completed"

echo "Installing refind"
cd /
refind-install
echo "Refind Installation completed"

sudo usermod -aG input $USER
sudo systemctl enable sddm
sudo ln -s /usr/lib/hyprpolkitagent/hyprpolkitagent /usr/local/bin/hyprpolkitagent









 qt5-graphicaleffects-5....    73.4 KiB   115 KiB/s 00:01 [------------------------------] 100%
 qt5-quickcontrols2-5.15...  1588.6 KiB  1293 KiB/s 00:01 [------------------------------] 100%
 ttf-droid-20121017-11-any




