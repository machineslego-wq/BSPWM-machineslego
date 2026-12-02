#!/bin/bash
# ==========================================================
# install-zram.sh — zram-своп для нетбука (Acer TravelMate B1 TMB118, 4 ГБ)
# ==========================================================
# Ставит zram-tools и настраивает сжатый swap в RAM:
#   ALGO=lz4        — минимум нагрузки на Celeron N4120
#   PERCENT=50      — ~2 ГБ zram при 4 ГБ RAM
#   PRIORITY=100    — zram используется раньше дискового swap
# Плюс /etc/sysctl.d/99-zram.conf:
#   vm.swappiness=100, vm.page-cluster=0
#
# Дисковый swap /dev/sda2 (8 ГБ, приоритет -2) остаётся как
# аварийный запас: zram с приоритетом 100 выигрывает у него.
#
# Профиль рассчитан на Celeron N4120 / 4 ГБ RAM. На другой
# машине скрипт откажется работать без --force.
#
# Использование:
#   ./scripts/install-zram.sh
#   ./scripts/install-zram.sh --dry-run
#   ./scripts/install-zram.sh --remove
#   ./scripts/install-zram.sh --remove --dry-run
#   ./scripts/install-zram.sh --force
# ==========================================================

set -euo pipefail

DRY=0
REMOVE=0
FORCE=0

usage() {
    cat <<'EOF'
Использование: ./scripts/install-zram.sh [флаги]

  -n, --dry-run   показать шаги, ничего не менять
      --remove    остановить zram, удалить конфиги и zram-tools
      --force     запустить профиль 50%/lz4 на не-N4120 (осознанно)
  -h, --help      эта справка

Без флагов: установить zram-tools и настроить zram под нетбук.
EOF
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --remove) REMOVE=1 ;;
        --force) FORCE=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

SUDO=()
if (( EUID != 0 )); then
    command -v sudo >/dev/null 2>&1 || die "нужен sudo или root"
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

write_file() {
    local dest=$1
    if (( DRY )); then
        printf '+ tee %s >/dev/null <<EOF\n' "$dest"
        cat
        printf 'EOF\n'
        return 0
    fi
    "${SUDO[@]}" tee "$dest" >/dev/null
}

backup_file() {
    local f=$1
    [ -f "$f" ] || return 0
    if (( DRY )); then
        printf '+ cp -a %s %s/\n' "$f" "$BACKUP"
        return 0
    fi
    "${SUDO[@]}" mkdir -p "$BACKUP"
    "${SUDO[@]}" cp -a "$f" "$BACKUP/$(basename "$f")"
    echo "  бэкап: $BACKUP/$(basename "$f")"
}

if (( ! DRY )) && (( EUID != 0 )); then
    sudo -v || die "не удалось получить права sudo"
fi

# ---------- удаление ----------

if (( REMOVE )); then
    echo "=== zram: удаление ==="
    if systemctl list-unit-files zramswap.service >/dev/null 2>&1; then
        run "${SUDO[@]}" systemctl disable --now zramswap.service || true
    fi
    run "${SUDO[@]}" rm -f /etc/sysctl.d/99-zram.conf
    run "${SUDO[@]}" sysctl --system || true

    if dpkg-query -W -f='${Status}' zram-tools 2>/dev/null |
       grep -q 'install ok installed'; then
        run "${SUDO[@]}" apt-get purge -y zram-tools
    fi

    # если пакет уже был удалён, conffile мог остаться
    run "${SUDO[@]}" rm -f /etc/default/zramswap

    if (( ! DRY )); then
        if [ -b /dev/zram0 ]; then
            "${SUDO[@]}" swapoff /dev/zram0 2>/dev/null || true
            "${SUDO[@]}" modprobe -r zram 2>/dev/null || true
        fi
        echo
        echo "Готово. zram и /etc/sysctl.d/99-zram.conf удалены."
        echo "Дисковый swap /dev/sda2 не тронут."
    else
        echo
        echo "DRY-RUN: ничего не изменено."
    fi
    exit 0
fi

# ---------- проверка железа ----------

CPU=$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo)
RAM_KB=$(awk '/^MemTotal:/{print $2}' /proc/meminfo)
RAM_MB=$((RAM_KB / 1024))
ZRAM_MB=$((RAM_MB / 2))

echo "=== zram для нетбука ==="
echo "CPU: $CPU"
echo "RAM: $RAM_MB MiB"
echo "Профиль: zram ${ZRAM_MB} MiB (50%), lz4, priority 100"

if ! grep -qi 'N4120' /proc/cpuinfo; then
    if (( FORCE )); then
        echo "Внимание: это не Celeron N4120 — профиль применён по --force." >&2
    else
        die "профиль рассчитан на Celeron N4120 (Acer TravelMate B1 TMB118). Для другой машины: --force"
    fi
fi

command -v apt-get >/dev/null 2>&1 || die "не найден apt-get"
command -v systemctl >/dev/null 2>&1 || die "не найден systemctl"

# ---------- установка ----------

BACKUP="/etc/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

echo
echo "[1/4] Устанавливаю zram-tools..."
run "${SUDO[@]}" apt-get -o Acquire::Retries=3 update
run "${SUDO[@]}" apt-get install -y zram-tools

if (( ! DRY )) && [ ! -x /usr/sbin/zramswap ]; then
    die "zram-tools установился, но /usr/sbin/zramswap не найден"
fi

echo
echo "[2/4] Пишу /etc/default/zramswap..."
backup_file /etc/default/zramswap
write_file /etc/default/zramswap <<'EOF'
# dotfiles: zram для нетбука Acer TravelMate B1 TMB118 (Celeron N4120, 4 ГБ RAM)
# 50% RAM ≈ 2 ГБ; lz4 — самый дешёвый по CPU алгоритм.
# PRIORITY=100 выше дискового swap (/dev/sda2, приоритет -2).
ALGO=lz4
PERCENT=50
PRIORITY=100
EOF

echo
echo "[3/4] Пишу /etc/sysctl.d/99-zram.conf..."
backup_file /etc/sysctl.d/99-zram.conf
write_file /etc/sysctl.d/99-zram.conf <<'EOF'
# dotfiles: zram в приоритете, диск трогаем как можно реже
vm.swappiness = 100
vm.page-cluster = 0
EOF

echo
echo "[4/4] Включаю zramswap и применяю sysctl..."
run "${SUDO[@]}" systemctl enable zramswap.service
run "${SUDO[@]}" systemctl restart zramswap.service
run "${SUDO[@]}" sysctl --system

if (( ! DRY )); then
    echo
    echo "=== Проверка ==="
    "${SUDO[@]}" systemctl is-active zramswap.service || true
    "${SUDO[@]}" /usr/sbin/zramctl || true
    echo "--- /proc/swaps ---"
    cat /proc/swaps
    echo "--- sysctl ---"
    "${SUDO[@]}" sysctl vm.swappiness vm.page-cluster || true
    echo
    echo "Готово. zram включён; дисковый swap /dev/sda2 оставлен как fallback."
else
    echo
    echo "DRY-RUN: ничего не изменено."
fi
