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
    echo "[1/3] Merging ignored files from old config/..."
    cp -an "$DOTFILES/config/." "$DOTFILES/.config/"
    rm -rf "$DOTFILES/config"
fi
if [ -d "$DOTFILES/local" ]; then
    cp -an "$DOTFILES/local/." "$DOTFILES/.local/"
    rm -rf "$DOTFILES/local"
fi

# CopyQ больше не в репозитории: снимаем ссылку и оставляем конфиг локально.
copyq="$HOME/.config/copyq"
if [ -L "$copyq" ]; then
    target=$(readlink -m "$copyq")
    case "$target" in
        "$DOTFILES"/*)
            echo "  copyq: detaching from repository..."
            tmp=$(mktemp -d)
            cp -a "$target/." "$tmp/" 2>/dev/null || true
            rm "$copyq"
            mkdir -p "$copyq"
            cp -a "$tmp/." "$copyq/" 2>/dev/null || true
            rm -rf "$tmp"
            ;;
    esac
fi
if [ -d "$DOTFILES/.config/copyq" ]; then
    mkdir -p "$HOME/.config/copyq"
    cp -an "$DOTFILES/.config/copyq/." "$HOME/.config/copyq/"
    rm -rf "$DOTFILES/.config/copyq"
fi

echo "[2/3] Removing old symlinks..."
bash "$DOTFILES/scripts/unlink.sh"

echo ""
echo "[3/3] Linking new layout..."
bash "$DOTFILES/scripts/link.sh" all

echo ""
echo "Done. Backups: ~/.dotfiles-backup-*"
