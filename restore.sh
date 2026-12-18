#!/usr/bin/env bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Restoring custom XBPS repositories..."
sudo mkdir -p /etc/xbps.d
sudo cp -r "$DIR/etc-files/xbps.d/"* /etc/xbps.d/

echo "==> Installing saved Void packages..."
sudo xbps-install -Sy $(cat "$DIR/pkglist.txt")

echo "==> Restoring ~/.config files, wallpaper, cursors, and plugins..."
mkdir -p ~/.config ~/Pictures ~/.local/share/hyprland ~/.local/share/icons ~/.icons/default
cp -r "$DIR/config/"* ~/.config/
[ -f "$DIR/.Xresources" ] && cp "$DIR/.Xresources" ~/.Xresources
[ -f "$DIR/pictures/aperture_wallpaper.jpg" ] && cp "$DIR/pictures/aperture_wallpaper.jpg" ~/Pictures/
cp -r "$DIR/local-share/hyprland/plugins" ~/.local/share/hyprland/
cp -r "$DIR/local-share/icons/Bibata-"* ~/.local/share/icons/

ln -sfn ~/.local/share/icons/Bibata-Modern-Classic ~/.icons/Bibata-Modern-Classic
printf '%s\n' '[Icon Theme]' 'Name=Default' 'Inherits=Bibata-Modern-Classic' > ~/.icons/default/index.theme

echo "==> Enabling runit services & groups..."
sudo usermod -aG _seatd,video,audio,input "$USER"
for svc in dbus seatd polkitd udevd NetworkManager emptty; do
    [ -d "/etc/sv/$svc" ] && sudo ln -sf "/etc/sv/$svc" /var/service/
done
sudo rm -f /var/service/lightdm

echo "==> Wiring PipeWire & ALSA..."
sudo mkdir -p /etc/pipewire/pipewire.conf.d /etc/alsa/conf.d
sudo ln -sf /usr/share/examples/pipewire/20-pipewire-pulse.conf /etc/pipewire/pipewire.conf.d/
sudo ln -sf /usr/share/alsa/alsa.conf.d/50-pipewire.conf /etc/alsa/conf.d/
sudo ln -sf /usr/share/alsa/alsa.conf.d/99-pipewire-default.conf /etc/alsa/conf.d/

echo "==> Restoring emptty greeter & sudo power rules..."
[ -f "$DIR/etc-files/emptty-conf" ] && sudo cp "$DIR/etc-files/emptty-conf" /etc/emptty/conf
[ -f "$DIR/etc-files/emptty-motd" ] && sudo cp "$DIR/etc-files/emptty-motd" /etc/emptty/motd
if [ -f "$DIR/etc-files/sudoers-power" ]; then
    sudo cp "$DIR/etc-files/sudoers-power" /etc/sudoers.d/power
    sudo chmod 0440 /etc/sudoers.d/power
fi

chsh -s /usr/bin/fish "$USER" || true
fc-cache -fv
echo "==> Done! Reboot into your Aperture Science Void Linux setup."

