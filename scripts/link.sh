#!/bin/bash
# =========================================================
# link.sh — линковка config/, local/ и домашних файлов в $HOME
# =========================================================
# Линкует всё, что лежит в репозитории. Команды local/bin, файлы
# local/share, скины MC и темы GIMP/CopyQ подключаются всегда.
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

# Битые ссылки на удалённые конфиги/команды из репозитория.
for dst in "$HOME"/.config/* "$HOME"/.local/bin/*; do
    [ -L "$dst" ] && [ ! -e "$dst" ] || continue
    case "$(readlink -m "$dst")" in
        "$DOTFILES"/*) rm -f "$dst"; echo "  prune:  $dst" ;;
    esac
done

# Все config/* -> ~/.config/*.
# GIMP и copyq — локальные профили, у них линкуем только темы.
for src in "$DOTFILES"/config/*; do
    [ -e "$src" ] || continue
    name=${src##*/}
    case "$name" in
        GIMP|copyq) continue ;;
    esac
    link "$src" "$HOME/.config/$name"
done
link "$DOTFILES/config/GIMP/3.0/themes/TokyoNight" "$HOME/.config/GIMP/3.0/themes/TokyoNight"
link "$DOTFILES/config/copyq/themes/tokyo-night.ini" "$HOME/.config/copyq/themes/tokyo-night.ini"

# Домашние файлы
for f in .bashrc .vimrc .xinitrc .xprofile .Xresources; do
    link "$DOTFILES/$f" "$HOME/$f"
done

# ~/.local/bin/<cmd> — поштучно: рядом лежат чужие nvim, tree-sitter, zed
for cmd in "$DOTFILES"/local/bin/*; do
    [ -f "$cmd" ] || continue
    link "$cmd" "$HOME/.local/bin/$(basename "$cmd")"
done

# ~/.local/share — все файлы с сохранением структуры
while IFS= read -r -d '' src; do
    rel=${src#"$DOTFILES/local/share/"}
    link "$src" "$HOME/.local/share/$rel"
done < <(find "$DOTFILES/local/share" -type f -print0)

# Обновить кэш .desktop и иконок, иначе меню могут не увидеть приложения.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
fi

# Стабильный путь к репозиторию: обои не зависят от имени каталога.
link "$DOTFILES" "$HOME/.local/share/dotfiles"

chmod +x "$DOTFILES"/local/bin/* 2>/dev/null || true

# GTK: GTK3 — Adwaita-dark + Tokyo Night из gtk-3.0/gtk.css,
# libadwaita (GTK4) — color-scheme и свой gtk.css.
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'
    gsettings set org.gnome.desktop.interface cursor-size 24
fi

# Flatpak: песочнице нужны settings.ini, gtk.css и конфиги Qt.
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user --filesystem=xdg-config/gtk-3.0:ro
    flatpak override --user --filesystem=xdg-config/gtk-4.0:ro
    flatpak override --user --filesystem=xdg-config/qt5ct:ro
    flatpak override --user --filesystem=xdg-config/qt6ct:ro
    flatpak override --user --nofilesystem=xdg-data/themes 2>/dev/null || true
    flatpak override --user --unset-env=QT_QPA_PLATFORMTHEME 2>/dev/null || true
    flatpak override --user --env=QT_QPA_PLATFORMTHEME=qt5ct
fi

echo "Done."
