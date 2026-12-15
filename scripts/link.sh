#!/bin/bash
# =========================================================
# link.sh — линковка config/, local/ и домашних файлов в $HOME
# =========================================================
#   ./scripts/link.sh            всё
#   ./scripts/link.sh common     шелл, редакторы, приложения, GTK
#   ./scripts/link.sh bspwm      common + X11-конфиги
#   ./scripts/link.sh sway       common + Wayland-конфиги
#
# Команды local/bin и скины MC линкуются всегда. Старые файлы
# уходят в ~/.dotfiles-backup-YYYYMMDD-HHMMSS.
# =========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

COMMON_CONFIG="bash fish nvim yazi btop cava easyeffects fastfetch
    newt mimeapps.list kitty alacritty gtk-3.0 gtk-4.0"
BSPWM_CONFIG="bspwm sxhkd polybar picom rofi dunst xdg-desktop-portal"
SWAY_CONFIG="sway waybar wofi mako foot swaylock swappy xdg-desktop-portal"
COMMON_HOME=".bashrc .vimrc"
BSPWM_HOME=".xinitrc .xprofile .Xresources"
ALL_CONFIG="$COMMON_CONFIG $BSPWM_CONFIG $SWAY_CONFIG"

case "${1:-all}" in
    all)
        configs="$ALL_CONFIG"
        home_files="$COMMON_HOME $BSPWM_HOME"
        ;;
    common)
        configs="$COMMON_CONFIG"
        home_files="$COMMON_HOME"
        ;;
    bspwm)
        configs="$COMMON_CONFIG $BSPWM_CONFIG"
        home_files="$COMMON_HOME $BSPWM_HOME"
        ;;
    sway)
        configs="$COMMON_CONFIG $SWAY_CONFIG"
        home_files="$COMMON_HOME"
        ;;
    *)
        echo "Usage: $0 [common|bspwm|sway|all]" >&2
        exit 1
        ;;
esac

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

# ~/.config/<pkg> — по выбранной группе.
# Если каталога нет в репозитории (локальный конфиг вроде copyq),
# не создаём битый симлинк.
for name in $configs; do
    if [ ! -e "$DOTFILES/config/$name" ]; then
        echo "  skip:   config/$name (нет в репозитории)" >&2
        continue
    fi
    link "$DOTFILES/config/$name" "$HOME/.config/$name"
done

# Домашние файлы
for f in $home_files; do
    link "$DOTFILES/$f" "$HOME/$f"
done

# Битые ссылки на удалённые команды: после переименования в PATH
# остаётся мусор, который указывает в репозиторий, но никуда не ведёт.
for dst in "$HOME"/.local/bin/*; do
    [ -L "$dst" ] && [ ! -e "$dst" ] || continue
    case "$(readlink -m "$dst")" in
        "$DOTFILES"/*) rm -f "$dst"; echo "  prune:  $dst" ;;
    esac
done

# ~/.local/bin/<cmd> — поштучно: рядом лежат чужие nvim, tree-sitter, zed
for cmd in "$DOTFILES"/local/bin/*; do
    [ -f "$cmd" ] || continue
    link "$cmd" "$HOME/.local/bin/$(basename "$cmd")"
done

# ~/.local/share/mc/skins/<skin>.ini
for skin in "$DOTFILES"/local/share/mc/skins/*; do
    link "$skin" "$HOME/.local/share/mc/skins/$(basename "$skin")"
done

# ~/.local/share/applications/*.desktop
for app in "$DOTFILES"/local/share/applications/*.desktop; do
    [ -f "$app" ] || continue
    link "$app" "$HOME/.local/share/applications/$(basename "$app")"
done

# ~/.local/share/icons/hicolor/<size>/apps/*
for icon in "$DOTFILES"/local/share/icons/hicolor/*/apps/*; do
    [ -f "$icon" ] || continue
    rel=${icon#"$DOTFILES/local/share/icons/hicolor/"}
    link "$icon" "$HOME/.local/share/icons/hicolor/$rel"
done

# Обновить кэш .desktop, иначе xdg-mime может не увидеть nsxiv-anim.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
fi

# Обновить кэш иконок для меню приложений.
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
fi

# Стабильный путь к репозиторию: обои не зависят от имени каталога.
link "$DOTFILES" "$HOME/.local/share/dotfiles"

chmod +x "$DOTFILES"/local/bin/* 2>/dev/null || true

# Тема по умолчанию — тёмная; themes/current не в git и его можно
# потерять после git clean -fdx. Переключатель — local/bin/theme.
if [ ! -e "$DOTFILES/themes/current" ]; then
    [ -L "$DOTFILES/themes/current" ] && rm -f "$DOTFILES/themes/current"
    ln -s desktop/dark "$DOTFILES/themes/current"
fi
THEME=$(readlink "$DOTFILES/themes/current" 2>/dev/null || true)
case "$THEME" in
    *light) THEME=light ;;
    *)      THEME=dark ;;
esac

# Тема и курсор: libadwaita (GTK4) понимает только color-scheme.
# Qt следует за GTK через QT_QPA_PLATFORMTHEME=gtk3 (см. сессии).
if command -v gsettings >/dev/null 2>&1; then
    if [ "$THEME" = light ]; then
        gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'
        gsettings set org.gnome.desktop.interface color-scheme 'default'
        gsettings set org.gnome.desktop.interface icon-theme 'Papirus'
    else
        gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
        gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
        gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
    fi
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
