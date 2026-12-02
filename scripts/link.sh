#!/bin/bash
# =========================================================
# link.sh — линковка .config/, .local/ и домашних файлов в $HOME
# =========================================================
# Каталоги в репозитории повторяют $HOME: .config/<pkg> -> ~/.config/<pkg>,
# .local/bin/<cmd> -> ~/.local/bin/<cmd>, .bashrc -> ~/.bashrc.
# Старые файлы уходят в ~/.dotfiles-backup-YYYYMMDD-HHMMSS.
# =========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

link() {
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        return 0
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$(dirname "$BACKUP$dst")"
        mv "$dst" "$BACKUP$dst"
        echo "  backup: $dst"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  link:   $dst"
}

# ~/.config/<pkg> — каталогами
for pkg in "$DOTFILES"/.config/*; do
    link "$pkg" "$HOME/.config/$(basename "$pkg")"
done

# ~/.local/bin/<cmd> — поштучно: рядом лежат чужие nvim, tree-sitter, zed
for cmd in "$DOTFILES"/.local/bin/*; do
    [ -f "$cmd" ] || continue
    link "$cmd" "$HOME/.local/bin/$(basename "$cmd")"
done

# ~/.local/share/mc/skins/<skin>.ini
for skin in "$DOTFILES"/.local/share/mc/skins/*; do
    link "$skin" "$HOME/.local/share/mc/skins/$(basename "$skin")"
done

# Домашние файлы
for f in .bashrc .vimrc .xinitrc .xprofile .Xresources; do
    [ -e "$DOTFILES/$f" ] && link "$DOTFILES/$f" "$HOME/$f"
done

chmod +x "$DOTFILES"/.local/bin/* 2>/dev/null || true

# Тёмная тема и курсор: libadwaita (GTK4) понимает только color-scheme.
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'
    gsettings set org.gnome.desktop.interface cursor-size 24
fi

# Flatpak: песочнице нужны settings.ini и QT_QPA_PLATFORMTHEME=gtk3.
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user --filesystem=xdg-config/gtk-3.0:ro
    flatpak override --user --filesystem=xdg-config/gtk-4.0:ro
    flatpak override --user --nofilesystem=xdg-config/qt5ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-config/qt6ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-data/themes 2>/dev/null || true
    flatpak override --user --unset-env=QT_QPA_PLATFORMTHEME 2>/dev/null || true
    flatpak override --user --env=QT_QPA_PLATFORMTHEME=gtk3
fi

echo "Done."
