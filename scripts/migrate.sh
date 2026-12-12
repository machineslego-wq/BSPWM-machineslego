#!/bin/bash
# ==========================================================
# migrate.sh — старые симлинки на структуру config/ и local/
# ==========================================================
# Запускать после git pull на машинах со старой раскладкой:
#   config/ + home/ + local/   (v1.9.0 и раньше)
#   .config/ + .local/         (промежуточная 2.0)
#
# Скрипт не удаляет реальные файлы: снимает только симлинки,
# ведущие в репозиторий, и возвращает локальные каталоги вроде
# GIMP и qt6ct обратно в ~/.config. Затем зовёт unlink.sh и
# link.sh all.
#
# Использование:
#   ./scripts/migrate.sh
#   ./scripts/migrate.sh --dry-run
#   ./scripts/migrate.sh --yes
# ==========================================================

set -u

DOTFILES=$(cd "$(dirname "$0")/.." && pwd)
DRY=0
YES=0

# Конфиги, которые link.sh линкует сам. Всё остальное, что смотрит
# в репозиторий из ~/.config, считается локальным и возвращается домой.
MANAGED="bash fish nvim yazi btop cava easyeffects fastfetch newt
    mimeapps.list kitty alacritty gtk-3.0 gtk-4.0
    bspwm sxhkd polybar picom rofi dunst xdg-desktop-portal
    sway waybar wofi mako foot swaylock swappy"

usage() {
    sed -n '2,18p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --yes|-y) YES=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

[ "$(id -u)" -ne 0 ] || die "запускай без sudo: ./scripts/migrate.sh"
cd "$DOTFILES" || die "нет каталога $DOTFILES"
[ -d config ] && [ -d local ] || die "нет config/ и local/ — сначала git pull"
[ -x scripts/unlink.sh ] && [ -x scripts/link.sh ] || die "нет scripts/unlink.sh или scripts/link.sh"

is_managed() {
    local name=$1 item
    for item in $MANAGED; do
        [ "$item" = "$name" ] && return 0
    done
    return 1
}

is_repo_link() {
    local target
    [ -L "$1" ] || return 1
    target=$(readlink -m "$1" 2>/dev/null) || return 1
    case "$target" in
        "$DOTFILES"|"$DOTFILES"/*) return 0 ;;
    esac
    return 1
}

move_local() {
    local src=$1 dst=$2
    [ "$src" != "$DOTFILES" ] || die "не переношу корень репозитория: $src"
    if (( DRY )); then
        printf '+ local: %s -> %s\n' "$src" "$dst"
        return 0
    fi
    rm -f "$dst"
    mv -- "$src" "$dst" || die "не удалось перенести $src"
    printf '  local:  %s -> %s\n' "$src" "$dst"
}

# После git pull старые игнорируемые файлы остаются в .config/, потому
# что git их не переносит: fish_variables (настройки Tide), functions/,
# completions/, GIMP, cava/shaders и т.п. Переносим их в config/.
migrate_generated_state() {
    local old="$DOTFILES/.config"
    [ -d "$old" ] || return 0

    local src rel dst
    while IFS= read -r src; do
        rel=${src#"$old/"}
        case "$rel" in
            fish/fishd.tmp.*) continue ;;
        esac
        dst="$DOTFILES/config/$rel"
        git -C "$DOTFILES" check-ignore -q "config/$rel" || continue

        if [ -e "$dst" ]; then
            # Tide хранит настройки в fish_variables. Если после миграции
            # там остались только дефолты, возвращаем старый файл.
            if [ "$rel" = "fish/fish_variables" ] &&
               grep -q '^SETUVAR tide_' "$src" 2>/dev/null &&
               ! grep -q '^SETUVAR tide_' "$dst" 2>/dev/null; then
                if (( DRY )); then
                    printf '+ restore: %s -> %s\n' "$src" "$dst"
                else
                    mv -- "$dst" "$dst.bak"
                    mv -- "$src" "$dst"
                    printf '  restore: %s -> %s\n' "$src" "$dst"
                fi
            fi
            continue
        fi

        if (( DRY )); then
            printf '+ state:   %s -> %s\n' "$src" "$dst"
            continue
        fi
        mkdir -p "$(dirname "$dst")"
        mv -- "$src" "$dst" || die "не удалось перенести $src"
        printf '  state:   %s -> %s\n' "$src" "$dst"
    done < <(find "$old" \( -type f -o -type l \) -print)
}

if (( ! DRY && ! YES )); then
    echo "Будут сняты старые симлинки и созданы ссылки на config/ и local/."
    echo "Реальные файлы не удаляются; GIMP, qt6ct и подобные вернутся в ~/.config."
    printf 'Продолжить? [y/N] '
    read -r answer || exit 1
    case "$answer" in
        y|Y|д|Д) ;;
        *) echo "Отменено."; exit 0 ;;
    esac
fi

# 1. Переносим сгенерированные файлы из старого .config/ в config/:
#    иначе Fisher/Tide теряют настройки, а GIMP и cava — свои данные.
migrate_generated_state

# 2. Локальные конфиги, которые старый link.sh линковал целиком:
#    GIMP, qt6ct, copyq и т.п. Возвращаем данные в ~/.config, чтобы
#    приложение продолжало их видеть, а в репозитории не было мусора.
for dst in "$HOME"/.config/*; do
    is_repo_link "$dst" || continue
    name=${dst##*/}
    is_managed "$name" && continue

    target=$(readlink -m "$dst" 2>/dev/null) || target=""
    src=""
    if [ -n "$target" ] && [ -e "$target" ]; then
        src=$target
    elif [ -e "$DOTFILES/config/$name" ]; then
        src="$DOTFILES/config/$name"
    fi
    [ -n "$src" ] && move_local "$src" "$dst"
done

# 3. Старые отдельные файлы, которые больше не входят в дотфайлы.
#    environment.d/90-qt.conf задавал Qt-тему, его заменил gtk3.
stale="$HOME/.config/environment.d/90-qt.conf"
if is_repo_link "$stale"; then
    if (( DRY )); then
        printf '+ remove: %s\n' "$stale"
    else
        rm -f "$stale"
        printf '  remove: %s\n' "$stale"
    fi
fi

# Палитра Ptyxis из старой раскладки.
for palette in "$HOME"/.local/share/org.gnome.Ptyxis/palettes/*; do
    is_repo_link "$palette" || continue
    if (( DRY )); then
        printf '+ remove: %s\n' "$palette"
    else
        rm -f "$palette"
        printf '  remove: %s\n' "$palette"
    fi
done

# 4. Снять оставшиеся симлинки в репозиторий и собрать заново.
if (( DRY )); then
    echo "+ ./scripts/unlink.sh"
    echo "+ ./scripts/link.sh all"
    echo
    echo "DRY-RUN: ничего не изменено."
    exit 0
fi

echo
echo "→ ./scripts/unlink.sh"
./scripts/unlink.sh || die "unlink.sh завершился с ошибкой"

echo
echo "→ ./scripts/link.sh all"
./scripts/link.sh all || die "link.sh завершился с ошибкой"

echo
echo "Проверка битых ссылок:"
broken=0
for dst in "$HOME"/.config/* "$HOME"/.local/bin/* \
           "$HOME"/.local/share/* "$HOME"/.local/share/mc/skins/* \
           "$HOME"/.local/share/applications/* \
           "$HOME"/.local/share/icons/hicolor/*/apps/*; do
    is_repo_link "$dst" || continue
    [ -e "$dst" ] && continue
    printf '  broken: %s\n' "$dst"
    broken=$((broken + 1))
done
if [ "$broken" -eq 0 ]; then
    echo "  нет"
fi

echo
echo "Готово. Перезайди в сессию: swaymsg reload / bspc wm -r."
echo "Если обновлялся с v1.9.0, проверь кастомные биндинги: старые"
echo "команды истории буфера и theme больше не существуют."
