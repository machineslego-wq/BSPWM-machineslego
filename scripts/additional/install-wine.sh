#!/bin/bash
# ==========================================================
# install-wine.sh — Wine для инди-игр; --steam ставит Steam + Proton
# ==========================================================
# По умолчанию: Wine (64 и 32 бита), winetricks, cabextract, p7zip,
# шрифты и драйверы OpenGL/Vulkan. Для 32-битных игр включает i386.
#
# --steam (он же --proton): Steam и драйверы OpenGL/Vulkan. Proton
# входит в Steam — включается в Настройки → Совместимость. Отдельно
# от Steam Proton не ставится; для одиночных .exe бери Wine.
#
# Использование (обычный пользователь, sudo внутри):
#   ./scripts/additional/install-wine.sh
#   ./scripts/additional/install-wine.sh --steam
#   ./scripts/additional/install-wine.sh --dry-run
#   ./scripts/additional/install-wine.sh --yes
# ==========================================================

set -euo pipefail

MODE=wine
DRY=0
YES=0

WINE_PKGS="wine wine64 wine32:i386 cabextract 7zip zenity
    unzip fonts-wine mesa-vulkan-drivers libgl1-mesa-dri"
STEAM_PKGS="steam-installer mesa-vulkan-drivers libgl1-mesa-dri"
WINETRICKS_URL="https://raw.githubusercontent.com/Winetricks/winetricks/master/src/winetricks"

usage() {
    sed -n '2,16p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

die() { echo "Ошибка: $*" >&2; exit 1; }

while (($#)); do
    case "$1" in
        --steam|--proton) MODE=steam ;;
        --wine) MODE=wine ;;
        --dry-run|-n) DRY=1 ;;
        --yes|-y) YES=1 ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; die "неизвестный аргумент: $1" ;;
    esac
    shift
done

if [ -r /etc/os-release ]; then
    . /etc/os-release
fi
[ "${ID:-}" = debian ] || echo "Внимание: скрипт рассчитан на Debian." >&2

run() {
    if (( DRY )); then
        printf '+ %s\n' "$*"
        return 0
    fi
    printf '+ %s\n' "$*"
    "$@"
}

APT_YES=()
if (( YES )); then
    APT_YES=(-y)
fi

if (( ! DRY )); then
    sudo -v || die "не удалось получить права sudo"
fi

if [ "$MODE" = wine ]; then
    echo "=== Wine для инди-игр ==="
else
    echo "=== Steam + Proton ==="
fi

# contrib/non-free: winetricks, steam-installer, шрифты.
if ! grep -qE '^deb(-src)?[[:space:]].*[[:space:]]contrib([[:space:]]|$)' /etc/apt/sources.list 2>/dev/null; then
    echo "-> Включаю contrib и non-free в sources.list..."
    run sudo cp /etc/apt/sources.list /etc/apt/sources.list.bak
    run sudo sed -i -E '/^deb(-src)?[[:space:]]/ s/ main non-free-firmware$/ main contrib non-free non-free-firmware/' /etc/apt/sources.list
fi

# i386 нужен и Wine (32-битные игры), и Steam (steam-libs-i386).
if ! dpkg --print-foreign-architectures | grep -qx i386; then
    echo "-> Включаю архитектуру i386..."
    run sudo dpkg --add-architecture i386
fi

echo "-> Обновляю индексы apt..."
run sudo apt-get update

if [ "$MODE" = wine ]; then
    run sudo apt-get install "${APT_YES[@]}" $WINE_PKGS
else
    run sudo apt-get install "${APT_YES[@]}" $STEAM_PKGS
fi

# winetricks ставим из upstream, чтобы не зависеть от contrib.
# Если winetricks уже есть (например, из apt) — не трогаем.
if [ "$MODE" = wine ] && ! command -v winetricks >/dev/null 2>&1; then
    if (( DRY )); then
        echo '+ install winetricks -> /usr/local/bin/winetricks'
    else
        echo "-> Устанавливаю winetricks (upstream)..."
        tmp=$(mktemp /tmp/winetricks-XXXXXX)
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL "$WINETRICKS_URL" -o "$tmp"
        else
            wget -qO "$tmp" "$WINETRICKS_URL"
        fi
        run sudo install -m 0755 "$tmp" /usr/local/bin/winetricks
        rm -f "$tmp"
    fi
fi

if (( DRY )); then
    echo
    echo "DRY-RUN: ничего не установлено."
    exit 0
fi

echo
if [ "$MODE" = wine ]; then
    command -v wine >/dev/null 2>&1 ||
        die "wine не появился в PATH — проверь apt."
    echo "Wine: $(wine --version 2>/dev/null)"
    cat <<'EOF'

Дальше:
  wine <игра.exe>     первый запуск создаст префикс ~/.wine
  winecfg             настройки префикса
  winetricks          библиотеки (vcrun2019, dotnet48 и т.п.)

Для 32-битной игры отдельный префикс:
  WINEARCH=win32 WINEPREFIX=~/.wine32 wine <игра.exe>

Слабый Celeron N4120 / 4 ГБ: 720p, низкие настройки, браузер закрыт.
Сначала попробуй нативную Linux-сборку игры — у Unity-инди она частая.
EOF
else
    cat <<'EOF'
Steam поставлен. При первом запуске прими лицензию:

  steam

Дальше: Настройки → Совместимость → включить Steam Play для всех игр.
Proton скачается при первом запуске игры.

Proton работает только с играми в Steam. Для одиночных .exe — Wine.
EOF
fi
