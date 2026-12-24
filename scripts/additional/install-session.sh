#!/bin/bash
# ==========================================================
# install-session.sh — сессии Sway/BSPWM в дисплей-менеджере
# ==========================================================
# Ставит .desktop в /usr/share/wayland-sessions (Sway) или
# /usr/share/xsessions (BSPWM). LightDM, GDM3 и SDDM читают
# эти каталоги, отдельная настройка не нужна.
#
# Использование:
#   ./scripts/additional/install-session.sh --sway
#   ./scripts/additional/install-session.sh --bspwm
#   ./scripts/additional/install-session.sh --both
#   ./scripts/additional/install-session.sh --dry-run --both
#   ./scripts/additional/install-session.sh --remove --sway
#   ./scripts/additional/install-session.sh --remove --both
# ==========================================================

set -euo pipefail

DRY=0
REMOVE=0
TARGETS=()

usage() {
    sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --sway|--bspwm) TARGETS+=("${1#--}") ;;
        --both) TARGETS+=(sway bspwm) ;;
        --remove) REMOVE=1 ;;
        --dry-run|-n) DRY=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

((${#TARGETS[@]})) || { usage >&2; die "укажи --sway, --bspwm или --both"; }

# Убираем повторы, сохраняя порядок.
unique=()
for t in "${TARGETS[@]}"; do
    case " ${unique[*]:-} " in
        *" $t "*) ;;
        *) unique+=("$t") ;;
    esac
done
TARGETS=("${unique[@]}")

if [ -n "${SUDO_USER:-}" ]; then
    REAL_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_HOME=$HOME
fi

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

session_info() {
    case "$1" in
        sway)
            DIR=/usr/share/wayland-sessions
            FILE=sway-session.desktop
            NAME='Sway (sway-session)'
            COMMENT='Start this one: Sway with the dotfiles environment (Qt, GTK, cursor, PATH)'
            EXEC="$REAL_HOME/.local/bin/sway-session"
            DESKTOP=sway
            ;;
        bspwm)
            DIR=/usr/share/xsessions
            FILE=bspwm-session.desktop
            NAME='BSPWM (bspwm-session)'
            COMMENT='Start this one: BSPWM with the dotfiles environment (Qt, GTK, cursor, PATH)'
            EXEC="$REAL_HOME/.local/bin/bspwm-session"
            DESKTOP='bspwm;'
            ;;
        *) die "неизвестная сессия: $1" ;;
    esac
}

desktop_entry() {
    cat <<EOF
[Desktop Entry]
Name=$NAME
Comment=$COMMENT
Exec=$EXEC
Type=Application
DesktopNames=$DESKTOP
EOF
}

if (( ! DRY && EUID != 0 )); then
    sudo -v || die "не удалось получить права sudo"
fi

for target in "${TARGETS[@]}"; do
    session_info "$target"
    session="$DIR/$FILE"

    if (( REMOVE )); then
        run "${SUDO[@]}" rm -f "$session"
        continue
    fi

    if (( ! DRY )); then
        [ -x "$EXEC" ] || die "нет $EXEC — сначала ./scripts/link.sh"
    fi

    if (( DRY )); then
        echo "+ install -m 644 <desktop> $session"
        desktop_entry
        continue
    fi

    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    desktop_entry > "$tmp"
    run "${SUDO[@]}" install -m 644 "$tmp" "$session"
    rm -f "$tmp"
    trap - EXIT
done

if (( DRY )); then
    echo
    echo "DRY-RUN: ничего не изменено."
elif (( REMOVE )); then
    echo "Сессии удалены."
else
    echo "Готово. В меню входа выбери «… (…-session)»."
    echo "LightDM, GDM3 и SDDM читают /usr/share/xsessions и /usr/share/wayland-sessions."
fi
