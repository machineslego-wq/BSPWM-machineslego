#!/bin/bash
# =========================================================
# unlink.sh — удаление симлинков, ведущих в репозиторий
# =========================================================
# Проходит по домашним каталогам и снимает только свои ссылки:
# реальные файлы и чужие симлинки не трогает.
# =========================================================

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
removed=0

for dst in "$HOME"/.[!.]* "$HOME"/.config/* "$HOME"/.local/bin/* \
           "$HOME"/.local/share/mc/skins/*; do
    [ -L "$dst" ] || continue
    case "$(readlink -f "$dst")" in
        "$DOTFILES"/*)
            rm "$dst"
            echo "  unlink: $dst"
            removed=$((removed + 1))
            ;;
    esac
done

echo "Removed: $removed"
echo "Backups: ~/.dotfiles-backup-*"
