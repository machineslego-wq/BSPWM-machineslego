#!/bin/bash
# ==========================================================
# software.sh — дополнительный софт (не нужен для сессии)
# ==========================================================
# Debian 13 Trixie. Запускается после install.sh, если нужны
# редакторы, медиа, архиваторы и прочее.
# ==========================================================

PKGS="lazygit ripgrep htop ranger btop micro tty-clock tmux
    mousepad udiskie nfs-common lxrandr redshift gnome-disk-utility
    strawberry mpv vlc obs-studio nsxiv
    7zip xarchiver zathura zathura-pdf-poppler mupdf
    gimp inkscape libreoffice libreoffice-gtk3
    cava easyeffects calf-plugins"

echo "=== Installing Additional Software (Установка дополнительного софта) ==="
sudo -v || { echo "sudo required" >&2; exit 1; }
sudo apt update
sudo apt install -y $PKGS

echo ""
echo "Optional Flatpak apps:"
echo "  flatpak install flathub com.obsproject.Studio"
echo "  flatpak install flathub org.telegram.desktop"
echo "  flatpak install flathub org.gimp.GIMP"
