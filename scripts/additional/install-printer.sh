#!/bin/bash
# ==========================================================
# install-printer.sh — HP LaserJet MFP M28a: CUPS, печать и сканер
# ==========================================================
# M28a подключается только по USB. Печать идёт без драйверов HP:
# ipp-usb публикует принтер как IPP-over-USB на localhost, а CUPS
# ставит очередь с моделью `everywhere` (PWG/URF). Сканирование —
# sane-airscan по eSCL через тот же ipp-usb.
#
# hplip ставится как запасной драйвер, но hpaio для этой модели
# сломан (виснет на 4 минуты) и скрипт его отключает:
#   https://printserver.ink/blog/hp-m28-hplip-scan
# Поэтому hp:/usb-очередь не создаётся: ipp-usb и hplip делят USB
# и одновременно работать не могут.
#
# Использование (обычный пользователь, sudo внутри):
#   ./scripts/additional/install-printer.sh            пакеты + сервисы + очередь
#   ./scripts/additional/install-printer.sh --add      только очередь (принтер включён)
#   ./scripts/additional/install-printer.sh --status   CUPS, ipp-usb, сканер
#   ./scripts/additional/install-printer.sh --scan-test тестовый скан в /tmp
#   ./scripts/additional/install-printer.sh --remove   удалить очередь M28
#
# Скрипт идемпотентен: повторный запуск обновляет очередь, не плодит дубли.
# ==========================================================

set -euo pipefail

QUEUE_DEFAULT="HP-LaserJet-MFP-M28a"
PKGS="cups cups-filters cups-pk-helper system-config-printer
    ipp-usb avahi-daemon libnss-mdns usbutils
    sane-utils sane-airscan simple-scan
    hplip printer-driver-hpcups"

if [ -n "${SUDO_USER:-}" ]; then
    REAL_USER=$SUDO_USER
else
    REAL_USER=$USER
fi

as_root() {
    if ((EUID == 0)); then
        "$@"
    else
        sudo "$@"
    fi
}

usage() {
    cat <<'EOF'
Использование: ./scripts/additional/install-printer.sh [флаги]

  (без флагов)   поставить пакеты, включить сервисы, создать очередь
  --add          только добавить/обновить очередь печати
  --status       состояние CUPS, ipp-usb и сканера
  --scan-test    сделать тестовый скан в /tmp/printer-scan.png
  --remove       удалить очередь принтера
  -h, --help     эта справка
EOF
}

die() { echo "Ошибка: $*" >&2; exit 1; }

# Имена очередей CUPS, относящихся к M28/M31.
queue_names() {
    lpstat -v 2>/dev/null | awk '
        tolower($0) ~ /m28|m31/ { sub(/:$/, "", $3); print $3 }'
}

# Ждём, пока ipp-usb поднимет принтер и avahi его объявит.
wait_uri() {
    local i uri
    for i in {1..12}; do
        uri=$(driverless 2>/dev/null | grep -E '^ipp://' \
            | grep -iE 'm28|m31' | head -1) || true
        if [ -n "$uri" ]; then
            printf '%s\n' "$uri"
            return 0
        fi
        sleep 1
    done
    return 1
}

add_queue() {
    if ! systemctl is-active --quiet cups; then
        die "CUPS не запущен: systemctl start cups"
    fi

    echo "Ищу принтер через ipp-usb (до 20 секунд)..."
    local uri queue
    if ! lsusb 2>/dev/null | grep -qi '03f0:'; then
        echo "USB-устройства HP не видно (lsusb)." >&2
        echo "Включи принтер и проверь кабель, потом: $0 --add" >&2
        return 1
    fi
    if ! uri=$(wait_uri); then
        echo "Принтер не найден." >&2
        echo "Проверь: включён, подключён USB-кабелем, вывод 'ipp-usb status'." >&2
        echo "Старая очередь hp:/usb при запущенном ipp-usb не печатает." >&2
        echo "После подключения: $0 --add" >&2
        return 1
    fi

    queue=$(queue_names | head -1)
    queue=${queue:-$QUEUE_DEFAULT}

    echo "Очередь: $queue"
    echo "URI:     $uri"
    as_root lpadmin -p "$queue" -E -v "$uri" -m everywhere
    as_root lpadmin -p "$queue" -o PageSize=A4 \
        || echo "  A4 по умолчанию не задался — выставь в http://localhost:631" >&2
    as_root lpadmin -d "$queue"
    echo "Готово. Печать: lp -d $queue <файл>, настройки: http://localhost:631"
}

show_status() {
    local s dev
    echo "Сервисы:"
    for s in cups avahi-daemon ipp-usb; do
        printf '  %-14s %s\n' "$s" "$(systemctl is-active "$s" 2>/dev/null || true)"
    done

    echo
    echo "ipp-usb:"
    ipp-usb status 2>/dev/null | sed 's/^/  /' || echo "  демон не запущен (нет принтера?)"

    echo
    echo "Очереди CUPS:"
    lpstat -p -d 2>&1 | sed 's/^/  /'

    echo
    echo "URI очередей:"
    lpstat -v 2>&1 | sed 's/^/  /'

    echo
    echo "Драйверные (driverless) устройства:"
    driverless 2>/dev/null | sed 's/^/  /' || true

    echo
    echo "Сканеры (SANE):"
    if dev=$(scanimage -L 2>/dev/null) && [ -n "$dev" ]; then
        printf '%s\n' "$dev" | sed 's/^/  /'
    else
        echo "  не найдены"
    fi
}

scan_test() {
    local dev out=/tmp/printer-scan.png
    dev=$(scanimage -L 2>/dev/null \
        | sed -n "s/^device \`\(airscan:[^']*\)'.*/\1/p" | head -1) || true
    if [ -z "$dev" ]; then
        die "eSCL-сканер не найден. Принтер включён? Проверь: $0 --status"
    fi

    echo "Сканирую: $dev"
    timeout 120 scanimage -d "$dev" --format=png --resolution 150 \
        --output-file "$out"
    file "$out"
    echo "Результат: $out"
}

remove_queue() {
    local queue removed=0
    while read -r queue; do
        [ -n "$queue" ] || continue
        as_root lpadmin -x "$queue"
        removed=1
    done < <(queue_names)

    if ((removed)); then
        echo "Очередь удалена. Сканирование не затронуто."
    else
        echo "Очередей M28/M31 нет."
    fi
}

case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    --status) show_status; exit 0 ;;
    --scan-test) scan_test; exit 0 ;;
    --remove) remove_queue; exit 0 ;;
    --add) add_queue; exit 0 ;;
    "") ;;
    *) usage >&2; die "неизвестный аргумент: $1" ;;
esac

# --- Полная установка ---
echo "=== HP LaserJet MFP M28a ==="
as_root true || die "нужен sudo"
as_root apt update
as_root apt install -y $PKGS

echo
echo "[1/4] Сервисы..."
as_root systemctl enable --now cups avahi-daemon
# ipp-usb — статический unit, обычно стартует по udev при подключении.
as_root systemctl start ipp-usb.service 2>/dev/null || true

echo "[2/4] Права..."
as_root usermod -aG lpadmin,lp "$REAL_USER"
echo "  $REAL_USER добавлен в lpadmin и lp (нужен повторный вход)."

# hpaio для M28a виснет; сканируем только через sane-airscan.
if grep -qx hpaio /etc/sane.d/dll.d/hplip 2>/dev/null; then
    as_root sed -i \
        's/^hpaio$/#hpaio  # M28a: hpaio сломан, сканируем через sane-airscan/' \
        /etc/sane.d/dll.d/hplip
    echo "  hpaio отключён в /etc/sane.d/dll.d/hplip."
fi

echo "[3/4] Очередь печати..."
add_queue || echo "  Пропущено: принтер не подключён."

echo "[4/4] Итог."
show_status
