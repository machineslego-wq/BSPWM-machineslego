#!/bin/bash
# ==========================================================
# install-bspwm-session.sh — сессия BSPWM в LightDM/GDM3/SDDM
# ==========================================================
# Кладёт /usr/share/xsessions/bspwm-session.desktop, который
# запускает ~/.local/bin/bspwm-session. Все три DM читают этот
# каталог, поэтому отдельная настройка под каждый не нужна.
#
# Использование:
#   ./scripts/install-bspwm-session.sh
#   ./scripts/install-bspwm-session.sh --remove
#   ./scripts/install-bspwm-session.sh --dry-run
# ==========================================================

set -euo pipefail

SESSION=/usr/share/xsessions/bspwm-session.desktop
NAME='BSPWM (bspwm-session)'
COMMENT='Start this one: BSPWM with the dotfiles environment (Qt, GTK, cursor, PATH)'
DRY=0
REMOVE=0

usage() {
    cat <<'EOF'
Использование: ./scripts/install-bspwm-session.sh [--remove|--dry-run]

  без аргументов  установить сессию в /usr/share/xsessions
  --remove        удалить сессию
  --dry-run, -n   показать, что будет сделано
EOF
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --remove) REMOVE=1 ;;
        --dry-run|-n) DRY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

if [ -n "${SUDO_USER:-}" ]; then
    REAL_USER=$SUDO_USER
    REAL_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_USER=$USER
    REAL_HOME=$HOME
fi

EXEC="$REAL_HOME/.local/bin/bspwm-session"

SUDO=()
if (( EUID != 0 )); then
    SUDO=(sudo)
fi

run() {
    if (( DRY )); then
        printf '+ %s\n' "$*"
        return 0
    fi
    printf '+ %s\n' "$*"
    "$@"
}

if (( REMOVE )); then
    run "${SUDO[@]}" rm -f "$SESSION"
    (( DRY )) || echo "Сессия удалена."
    exit 0
fi

[ -x "$EXEC" ] || die "нет $EXEC — сначала ./scripts/link.sh bspwm"

if ! command -v bspwm >/dev/null 2>&1; then
    echo "Внимание: bspwm не найден; файл сессии всё равно будет создан." >&2
fi

DM_FOUND=0
for dm in /usr/sbin/lightdm /usr/bin/lightdm \
          /usr/sbin/gdm3 /usr/bin/gdm3 \
          /usr/bin/sddm /usr/sbin/sddm; do
    [ -x "$dm" ] && DM_FOUND=1 && break
done
if (( ! DM_FOUND )); then
    echo "Внимание: LightDM/GDM3/SDDM не найдены; файл сессии всё равно будет создан." >&2
fi

desktop_entry() {
    cat <<EOF
[Desktop Entry]
Name=$NAME
Comment=$COMMENT
Exec=$EXEC
Type=Application
DesktopNames=bspwm;
EOF
}

if (( DRY )); then
    echo "+ install -m 644 <desktop> $SESSION"
    desktop_entry
    exit 0
fi

if (( EUID != 0 )); then
    sudo -v || die "не удалось получить права sudo"
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
desktop_entry > "$tmp"

run "${SUDO[@]}" install -m 644 "$tmp" "$SESSION"

echo "Готово: $SESSION"
echo "В меню входа выбери «$NAME»."
echo "LightDM, GDM3 и SDDM читают /usr/share/xsessions — отдельная настройка не нужна."
