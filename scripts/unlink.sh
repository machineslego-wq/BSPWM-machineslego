#!/bin/bash
# =========================================================
# unlink.sh — Безопасное удаление симлинков, созданных link.sh
# =========================================================

# Динамически определяем корень репозитория (так же, как в link.sh)
DOTFILES="${DOTFILES:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"

if [ ! -d "$DOTFILES" ]; then
    echo "Error: repository not found (Ошибка: репозиторий не найден): $DOTFILES"
    exit 1
fi

echo "Removing symlinks pointing to (Удаляю симлинки, ведущие в) $DOTFILES"
echo ""

removed=0
skipped=0

check_and_remove() {
    local link_path="$1"

    if [ -L "$link_path" ]; then
        local target
        target=$(readlink -m -- "$link_path" 2>/dev/null) || target=$(readlink -- "$link_path")

        # Удаляем только если ссылка ведет в наш репозиторий
        case "$target" in
            "$DOTFILES"/*)
                rm "$link_path"
                echo "  unlink (удалена ссылка): $link_path"
                removed=$((removed + 1))
                ;;
            *)
                skipped=$((skipped + 1))
                ;;
        esac
    elif [ -e "$link_path" ]; then
        skipped=$((skipped + 1))
    fi
}

# 1. Чистим ~/.config/
if [ -d "$HOME/.config" ]; then
    for item in "$HOME/.config"/*; do
        [ -e "$item" ] || [ -L "$item" ] || continue
        check_and_remove "$item"
    done
fi
# 1b. Остатки старых установок (в репозитории их больше нет):
# 90-qt.conf от Qt-палитр и палитра Ptyxis.
check_and_remove "$HOME/.config/environment.d/90-qt.conf"
check_and_remove "$HOME/.local/share/org.gnome.Ptyxis/palettes/tokyo-night.palette"

# 2. Чистим файлы в ~/ (автоматически берем список из папки home репозитория)
if [ -d "$DOTFILES/home" ]; then
    for file in "$DOTFILES/home"/*; do
        [ -e "$file" ] || continue
        file_name=$(basename "$file")
        check_and_remove "$HOME/.$file_name"
    done
fi

# 3. Чистим команды в ~/.local/bin/ (список берём из local/bin репозитория)
if [ -d "$DOTFILES/local/bin" ]; then
    for cmd in "$DOTFILES/local/bin"/*; do
        [ -e "$cmd" ] || continue
        # Документация в local/bin — не команда (симлинка нет и не было).
        case $cmd in *.md) continue ;; esac
        check_and_remove "$HOME/.local/bin/$(basename "$cmd")"
    done
fi

# 4. Чистим скины MC в ~/.local/share/mc/skins/
if [ -d "$DOTFILES/local/share/mc/skins" ]; then
    for skin in "$DOTFILES/local/share/mc/skins"/*.ini; do
        [ -e "$skin" ] || continue
        check_and_remove "$HOME/.local/share/mc/skins/$(basename "$skin")"
    done
fi

echo ""
echo "Symlinks removed (Удалено симлинков): $removed"
if [ "$skipped" -gt 0 ]; then
    echo "Skipped (Пропущено) (real files or links not in repo / реальные файлы или ссылки не в репо): $skipped"
fi

echo ""
echo "Done. (Готово.) If you want to restore your configs, they are in (Если хочешь вернуть свои конфиги, они лежат в) ~/.dotfiles-backup-*"