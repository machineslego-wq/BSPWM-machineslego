#!/bin/bash
# =========================================================
# link.sh — умная линковка config/ и home/ в систему
# =========================================================

# Динамически определяем корень репозитория, если переменная не задана извне
DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

if [ ! -d "$DOTFILES" ]; then
    echo "Error: repository not found (Ошибка: репозиторий не найден): $DOTFILES"
    exit 1
fi

mkdir -p "$BACKUP"
echo "Backup of old configs (Бэкап старых конфигов): $BACKUP"

link_item() {
    local src="$1"
    local dst="$2"

    if [ -L "$dst" ]; then
        rm "$dst"
    elif [ -e "$dst" ]; then
        mkdir -p "$(dirname "$BACKUP/$dst")"
        mv "$dst" "$BACKUP/$dst"
        echo "  backup (бэкап): $dst"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  link (ссылка):   $dst -> $src"
}

# 1. Линкуем config/ -> ~/.config/
echo "--- Installing configs to ~/.config (Установка конфигов в ~/.config) ---"
if [ -d "$DOTFILES/config" ]; then
    for pkg in "$DOTFILES/config"/*; do
        [ -d "$pkg" ] || continue
        pkg_name=$(basename "$pkg")
        link_item "$pkg" "$HOME/.config/$pkg_name"
    done
fi

# 2. Линкуем home/ -> ~/ (добавляя точку к именам файлов)
echo "--- Installing files to ~/ (Установка файлов в ~/) ---"
if [ -d "$DOTFILES/home" ]; then
    for file in "$DOTFILES/home"/*; do
        [ -e "$file" ] || continue
        file_name=$(basename "$file")
        link_item "$file" "$HOME/.$file_name"
    done
fi

# 3. Линкуем local/bin/ -> ~/.local/bin/ (команды в PATH, поштучно)
# Поштучно, а не симлинком каталога: в ~/.local/bin лежат и чужие файлы
# (nvim, tree-sitter, zed) — их трогать нельзя.
echo "--- Installing commands to ~/.local/bin (Установка команд) ---"
if [ -d "$DOTFILES/local/bin" ]; then
    for cmd in "$DOTFILES/local/bin"/*; do
        [ -e "$cmd" ] || continue
        # Документация живёт в docs/, но на случай старых *.md рядом — не
        # линкуем и не ставим +x.
        case $cmd in *.md) continue ;; esac
        chmod +x "$cmd"
        cmd_name=$(basename "$cmd")
        link_item "$cmd" "$HOME/.local/bin/$cmd_name"
    done
fi

# 4. Линкуем local/share/mc/skins/ -> ~/.local/share/mc/skins/
echo "--- Installing mc skins to ~/.local/share/mc/skins/ (Установка скинов MC) ---"
if [ -d "$DOTFILES/local/share/mc/skins" ]; then
    for skin in "$DOTFILES/local/share/mc/skins"/*.ini; do
        [ -e "$skin" ] || continue
        skin_name=$(basename "$skin")
        link_item "$skin" "$HOME/.local/share/mc/skins/$skin_name"
    done
fi

# 5. Права на скрипты
echo "--- Setting permissions (+x) (Выставление прав (+x)) ---"
chmod +x "$HOME/.config/sxhkd/scripts/"*.sh 2>/dev/null
chmod +x "$HOME/.config/polybar/launch.sh" 2>/dev/null
chmod +x "$HOME/.config/bspwm/bspwmrc" 2>/dev/null

# 6. Тёмная тема и курсор через gsettings
# GTK3/GTK4 читают settings.ini, но в GNOME значения из gsettings/dconf и
# XSETTINGS перекрывают файл. libadwaita (GTK4) вообще игнорирует
# gtk-theme-name и берёт тёмный вид только из color-scheme, поэтому одной
# Adwaita-dark в settings.ini мало.
# Курсор: без явной настройки GTK-приложения (LibreOffice Writer) рисуют
# схему 'default' (Adwaita), и она не совпадает с Bibata в Sway/XWayland.
# Размер тот же, что XCURSOR_SIZE в xinitrc и sway-session.
# Только от пользователя: под root dconf-база в его ~/.config стала бы
# root-owned.
if [ "$(id -u)" -ne 0 ] && command -v gsettings >/dev/null 2>&1; then
    echo "--- Setting GTK theme and cursor (Тема и курсор GTK) ---"
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Ice'
    gsettings set org.gnome.desktop.interface cursor-size 24
fi

# 7. Применяем темы для Flatpak (если Flatpak установлен)
# Своих палитр в проекте нет: песочнице нужен только settings.ini и тёмный
# вид. Qt внутри Flatpak следует за GTK через платформенную тему gtk3.
if command -v flatpak >/dev/null 2>&1; then
    echo "--- Applying Flatpak theme overrides ---"
    flatpak override --user --filesystem=xdg-config/gtk-3.0:ro
    flatpak override --user --filesystem=xdg-config/gtk-4.0:ro
    # Снимаем override'ы от удалённых Qt-палитр и каталога тем.
    flatpak override --user --nofilesystem=xdg-config/qt5ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-config/qt6ct 2>/dev/null || true
    flatpak override --user --nofilesystem=xdg-data/themes 2>/dev/null || true
    flatpak override --user --unset-env=QT_QPA_PLATFORMTHEME 2>/dev/null || true
    flatpak override --user --env=QT_QPA_PLATFORMTHEME=gtk3
fi

echo "Done. (Готово.)"