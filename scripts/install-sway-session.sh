#!/bin/bash
# ==========================================================
# install-sway-session.sh — сессия Sway в GDM (Wayland)
# ==========================================================
# Кладёт /usr/share/wayland-sessions/sway-session.desktop, который
# запускает ~/.local/bin/sway-session. В GDM пункт называется
# «Sway (sway-session)» — его и нужно выбирать.
#
# Использование:
#   ./scripts/install-sway-session.sh
#   ./scripts/install-sway-session.sh --remove
#   ./scripts/install-sway-session.sh --dry-run
# ==========================================================

set -euo pipefail

SESSION=/usr/share/wayland-sessions/sway-session.desktop
NAME='Sway (sway-session)'
COMMENT='Start this one: Sway with the dotfiles environment (Qt, GTK, cursor, PATH)'
DRY=0
REMOVE=0

usage() {
    sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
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

EXEC="$REAL_HOME/.local/bin/sway-session"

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

[ -x "$EXEC" ] ||
    die "нет $EXEC — сначала ./scripts/link.sh sway"
if [ ! -d /etc/gdm3 ] && ! command -v gdm3 >/dev/null 2>&1; then
    echo "Внимание: gdm3 не найден; файл сессии всё равно будет создан." >&2
fi

desktop_entry() {
    cat <<EOF
[Desktop Entry]
Name=$NAME
Comment=$COMMENT
Exec=$EXEC
Type=Application
DesktopNames=sway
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
echo "В GDM выбери «$NAME»."
