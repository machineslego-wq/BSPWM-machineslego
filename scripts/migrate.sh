#!/bin/bash
# =========================================================
# migrate.sh — одноразовый переезд на структуру .config/.local
# =========================================================
# Снимает старые ссылки (config/, local/, home/) и линкует новую.
# Систему не трогает. После установки на всех машинах удалить.
# =========================================================

set -u

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)

echo "=== migrate: old -> ~/.config, ~/.local ==="
echo "Repository: $DOTFILES"
echo ""

# Git не переносит ignored-файлы: Fish/Tide, CopyQ, GIMP и btop.log
# остаются в старом config/. Копируем их в новый .config/ без перезаписи.
if [ -d "$DOTFILES/config" ]; then
    echo "[0/3] Merging ignored files from old config/..."
    cp -an "$DOTFILES/config/." "$DOTFILES/.config/"
    rm -rf "$DOTFILES/config"
fi
if [ -d "$DOTFILES/local" ]; then
    cp -an "$DOTFILES/local/." "$DOTFILES/.local/"
    rm -rf "$DOTFILES/local"
fi

echo "[1/3] Removing old symlinks..."
bash "$DOTFILES/scripts/unlink.sh"

echo ""
echo "[2/3] Linking new layout..."
bash "$DOTFILES/scripts/link.sh" all

echo ""
echo "Done. Backups: ~/.dotfiles-backup-*"
