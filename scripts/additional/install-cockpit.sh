#!/bin/bash
# ==========================================================
# install-cockpit.sh — Cockpit web panel на Debian 13
# ==========================================================
# Ставит Cockpit и включает cockpit.socket. Подходит для любой
# машины: travelmate, lamer-deb и т.д. Скрипт не привязан к
# hostname и печатает все LAN-адреса для входа.
#
# Использование:
#   ./scripts/additional/install-cockpit.sh
#   ./scripts/additional/install-cockpit.sh --dry-run
#   ./scripts/additional/install-cockpit.sh --remove
#   ./scripts/additional/install-cockpit.sh --remove --dry-run
# ==========================================================

set -euo pipefail

DRY=0
REMOVE=0
PKGS="cockpit cockpit-storaged cockpit-networkmanager cockpit-packagekit"

usage() {
    sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --remove) REMOVE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

[ -f /etc/debian_version ] || die "скрипт рассчитан на Debian"
command -v apt-get >/dev/null || die "не найден apt-get"
command -v systemctl >/dev/null || die "не найден systemctl"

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

if (( ! DRY && EUID != 0 )); then
    sudo -v || die "не удалось получить права sudo"
fi

if (( REMOVE )); then
    echo "=== Cockpit: удаление ==="
    run "${SUDO[@]}" systemctl disable --now cockpit.socket 2>/dev/null || true
    run "${SUDO[@]}" apt-get purge -y cockpit cockpit-storaged cockpit-networkmanager \
        cockpit-packagekit cockpit-ws cockpit-bridge cockpit-system
    echo
    echo "Готово. Если зависимости больше не нужны: sudo apt-get autoremove"
    exit 0
fi

echo "=== Cockpit: установка ==="

if (( ! DRY )) && command -v ss >/dev/null 2>&1 &&
   ss -ltn 2>/dev/null | grep -q ':9090 ' &&
   ! systemctl is-active --quiet cockpit.socket; then
    die "порт 9090 уже занят — Cockpit не сможет запуститься"
fi

run "${SUDO[@]}" apt-get update
run "${SUDO[@]}" apt-get install -y $PKGS
run "${SUDO[@]}" systemctl enable --now cockpit.socket

if (( ! DRY )); then
    if ! systemctl is-active --quiet cockpit.socket; then
        systemctl status cockpit.socket --no-pager || true
        die "cockpit.socket не запустился"
    fi
fi

echo
echo "=== Готово ==="
LOGIN_USER=${SUDO_USER:-$(id -un)}
echo "Открой в браузере:"
if command -v ip >/dev/null 2>&1; then
    ip -4 -o addr show scope global 2>/dev/null |
        awk '{print $4}' | cut -d/ -f1 | sort -u |
        while read -r addr; do
            echo "  https://$addr:9090"
        done
else
    echo "  https://$(hostname -I 2>/dev/null | awk '{print $1}'):9090"
fi
echo
echo "Логин: системный пользователь $LOGIN_USER и его пароль."
echo "Сертификат самоподписанный — браузер покажет предупреждение, это нормально."
echo "Для доступа из интернета не открывай 9090 напрямую: используй VPN или SSH-туннель."
echo "Подробнее: docs/cockpit.md"
