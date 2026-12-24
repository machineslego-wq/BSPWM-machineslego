#!/bin/bash
# ==========================================================
# install-zram.sh — zram-своп под конкретную машину
# ==========================================================
# Ставит zram-tools и настраивает сжатый swap в RAM.
# Пресеты выбираются в меню при запуске (или флагом --preset):
#
#   laptop   NIPOGI LX15 Pro, Ryzen 5 7430U, 20 ГБ
#            zstd, 50% (~10 ГБ) — запас на браузер, IDE, контейнеры
#   pc       ПК lamer-deb, i5-11600K, 32 ГБ
#            zstd, 25% (~8 ГБ) — страховка от OOM для локальных LLM
#   netbook  Acer TravelMate B1 TMB118, Celeron N4120, 4 ГБ
#            lz4, 50% (~2 ГБ) — минимум нагрузки на слабый CPU
#
# Почему на ПК только 25%: zram — не «добавка памяти», а сжатый
# swap. Веса моделей llama.cpp лежат mmap-файлами с диска, в zram
# уходит анонимная память (KV-кэш, браузер, компиляторы). Маленький
# zram с zstd даёт запас без того, чтобы большие модели тонули в
# сжатии и жгли CPU. Дисковый swap остаётся вторым эшелоном.
#
# Общее для всех пресетов — /etc/sysctl.d/99-zram.conf:
#   vm.swappiness=100, vm.page-cluster=0
# PRIORITY=100 — zram выигрывает у дискового swap; диск скрипт
# не трогает (на нетбуке /dev/sda2, на ПК /dev/nvme0n1p3 и т.д.).
#
# Использование:
#   ./scripts/additional/install-zram.sh
#   ./scripts/additional/install-zram.sh --preset pc
#   ./scripts/additional/install-zram.sh --dry-run
#   ./scripts/additional/install-zram.sh --remove
#   ./scripts/additional/install-zram.sh --remove --dry-run
# ==========================================================

set -euo pipefail

DRY=0
REMOVE=0
PRESET=""

usage() {
    cat <<'EOF'
Использование: ./scripts/additional/install-zram.sh [флаги]

  -p, --preset NAME  пресет: laptop | pc | netbook
                     (без флага — меню выбора)
  -n, --dry-run      показать шаги, ничего не менять
      --remove       остановить zram, удалить конфиги и zram-tools
  -h, --help         эта справка

Без флагов: меню пресетов, затем настройка zram под выбранную машину.
EOF
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --dry-run|-n) DRY=1 ;;
        --remove) REMOVE=1 ;;
        -h|--help) usage; exit 0 ;;
        -p|--preset)
            (($# > 1)) || die "после $1 нужен пресет"
            PRESET=$2
            shift
            ;;
        --preset=*) PRESET=${1#*=} ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

case "$PRESET" in
    ""|laptop|pc|netbook) ;;
    *) die "неизвестный пресет: $PRESET (laptop | pc | netbook)" ;;
esac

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
        echo "Дисковый swap не тронут."
    else
        echo
        echo "DRY-RUN: ничего не изменено."
    fi
    exit 0
fi

# ---------- пресеты ----------

set_preset() {
    case "$1" in
        laptop)
            MACHINE="ноутбук NIPOGI LX15 Pro"
            ALGO=zstd
            PERCENT=50
            WHY="# 50% RAM ≈ 10 ГБ; zstd — Zen 3 тянет без просадок, сжатие лучше lz4."
            ;;
        pc)
            MACHINE="ПК lamer-deb"
            ALGO=zstd
            PERCENT=25
            WHY="# 25% RAM ≈ 8 ГБ — страховка от OOM, а не «добавка памяти»:
# веса LLM — mmap-файлы с диска, zram сжимает анонимную память."
            ;;
        netbook)
            MACHINE="нетбук Acer TravelMate B1 TMB118"
            ALGO=lz4
            PERCENT=50
            WHY="# 50% RAM ≈ 2 ГБ; lz4 — самый дешёвый по CPU алгоритм."
            ;;
    esac
}

preset_line() {
    local name=$1 num=$2
    set_preset "$name"
    printf '  %s) %-8s %s → %s, %d%%\n' "$num" "$name" "$MACHINE" "$ALGO" "$PERCENT"
}

choose_preset() {
    local answer
    echo
    echo "Пресеты zram:"
    preset_line laptop  1
    preset_line pc      2
    preset_line netbook 3
    echo
    while :; do
        read -r -p "Выбери пресет [1-3, laptop|pc|netbook; Enter — отмена]: " answer ||
            { echo; echo "Отменено."; exit 0; }
        case "$answer" in
            1|laptop)  PRESET=laptop; break ;;
            2|pc)      PRESET=pc; break ;;
            3|netbook) PRESET=netbook; break ;;
            "") echo "Отменено."; exit 0 ;;
            *) echo "Не понял «$answer»: введи 1-3 или имя пресета." ;;
        esac
    done
}

if [ -z "$PRESET" ]; then
    choose_preset
fi

set_preset "$PRESET"

CPU=$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo)
RAM_KB=$(awk '/^MemTotal:/{print $2}' /proc/meminfo)
RAM_MB=$((RAM_KB / 1024))
ZRAM_MB=$((RAM_MB * PERCENT / 100))

echo
echo "=== zram: ${PRESET} ==="
echo "Хост: $(hostname)"
echo "CPU: $CPU"
echo "RAM: $RAM_MB MiB"
echo "Пресет: ${MACHINE} — ${ALGO}, ${PERCENT}% (~${ZRAM_MB} MiB), priority 100"

command -v apt-get >/dev/null 2>&1 || die "не найден apt-get"
command -v systemctl >/dev/null 2>&1 || die "не найден systemctl"

if (( ! DRY )) && (( EUID != 0 )); then
    sudo -v || die "не удалось получить права sudo"
fi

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
write_file /etc/default/zramswap <<EOF
# dotfiles: zram — ${MACHINE}
${WHY}
# PRIORITY=100 выше дискового swap: zram используется первым,
# диск остаётся аварийным запасом.
ALGO=${ALGO}
PERCENT=${PERCENT}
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
    if [ -r /sys/block/zram0/comp_algorithm ] &&
       ! grep -q "\[${ALGO}\]" /sys/block/zram0/comp_algorithm; then
        echo "Внимание: zram работает не на ${ALGO}: $(cat /sys/block/zram0/comp_algorithm)" >&2
    fi
    echo "--- /proc/swaps ---"
    cat /proc/swaps
    echo "--- sysctl ---"
    "${SUDO[@]}" sysctl vm.swappiness vm.page-cluster || true
    echo
    echo "Готово. zram включён; дисковый swap оставлен как fallback."
else
    echo
    echo "DRY-RUN: ничего не изменено."
fi
