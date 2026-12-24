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
           "$HOME"/.config/GIMP/3.0/themes/* "$HOME"/.config/copyq/themes/* \
           "$HOME"/.local/share/* "$HOME"/.local/share/mc/skins/* \
           "$HOME"/.local/share/applications/* \
           "$HOME"/.local/share/icons/hicolor/*/apps/*; do
    [ -L "$dst" ] || continue
    case "$(readlink -m "$dst")" in
        "$DOTFILES"|"$DOTFILES"/*)
            rm "$dst"
            echo "  unlink: $dst"
            removed=$((removed + 1))
            ;;
    esac
done

echo "Removed: $removed"
echo "Backups: ~/.dotfiles-backup-*"
