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

echo "[1/2] Removing old symlinks..."
bash "$DOTFILES/scripts/unlink.sh"

echo ""
echo "[2/2] Linking new layout..."
bash "$DOTFILES/scripts/link.sh" all

echo ""
echo "Done. Backups: ~/.dotfiles-backup-*"
