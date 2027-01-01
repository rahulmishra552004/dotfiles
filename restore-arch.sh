#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $EUID != 0 && -f /etc/arch-release ]] || { echo 'Run as your normal Arch user.' >&2; exit 1; }
[[ ${XDG_CONFIG_HOME:-$HOME/.config} == "$HOME/.config" ]] || exit 1
mapfile -t packages < setup/packages.txt
sudo pacman -Syu --needed "${packages[@]}"
# Stow cannot replace even the unmodified file supplied by useradd.
if [[ -f ~/.bashrc && ! -L ~/.bashrc ]] && cmp -s ~/.bashrc /etc/skel/.bashrc; then
    rm ~/.bashrc
fi
stow --no-folding -n -t "$HOME" -d arch sora
./install.sh arch --plugins
stow --no-folding -t "$HOME" -d arch sora
bash setup/build.sh

install_config() {
    if sudo test -e "$2" || sudo test -L "$2"; then
        sudo cmp -s "$1" "$2" || { echo "Config conflict: $2" >&2; exit 1; }
    else
        sudo install -Dm644 "$1" "$2"
    fi
}
for file in setup/sora-minimal/*; do
    install_config "$file" "/usr/share/sddm/themes/sora-minimal/${file##*/}"
done
install_config setup/99-sora-minimal.conf /etc/sddm.conf.d/99-sora-minimal.conf
install_config setup/policies.json /etc/firefox/policies/policies.json
bash setup/firefox.sh
bash setup/codex.sh
sudo systemctl enable NetworkManager bluetooth sddm systemd-timesyncd fstrim.timer
# Use regular unit files so systemd can enable template instances.
mkdir -p "$HOME/.config/systemd/user"
for unit in setup/units/*.service; do
    dest="$HOME/.config/systemd/user/${unit##*/}"
    if [[ -e $dest || -L $dest ]]; then
        cmp -s "$unit" "$dest" || { echo "Unit conflict: $dest" >&2; exit 1; }
    else
        install -m644 "$unit" "$dest"
    fi
done
systemctl --user daemon-reload
systemctl --user enable pipewire.socket pipewire-pulse.socket wireplumber.service hypridle.service \
    sora-{arch,monitor,stats}.service sora-clipboard@{text,image}.service
echo 'Ready. Reboot, choose Hyprland in SDDM, then open Neovim and allow Mason and Treesitter to finish.'
