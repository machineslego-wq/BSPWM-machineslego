#!/bin/bash
# ==========================================================
# install.sh — линковка дотфайлов, пакеты и правки /etc
# ==========================================================
#   ./scripts/install.sh            всё: common + BSPWM + Sway
#   ./scripts/install.sh --common   общие пакеты
#   ./scripts/install.sh --bspwm    common + BSPWM/X11
#   ./scripts/install.sh --sway     common + Sway
#
# Конфиги линкуются все (scripts/link.sh), флаг выбирает набор
# пакетов и сессий. Без флага ставится всё. Порядок: link.sh → apt.
# ==========================================================

if [ "$(id -u)" -eq 0 ]; then
    echo "Запускай без sudo: ./scripts/install.sh" >&2
    exit 1
fi

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

usage() {
    cat <<'USAGE'
Использование: ./scripts/install.sh [--common|--bspwm|--sway]

  без флага  всё: common + BSPWM + Sway, обе сессии
  --common   общие пакеты (шелл, редакторы, приложения, GTK)
  --bspwm    common + BSPWM/X11
  --sway     common + Sway
USAGE
}

COMMON="libfuse2t64 qt5-gtk-platformtheme qt6-gtk-platformtheme flatpak
    fonts-jetbrains-mono fonts-font-awesome fonts-noto-color-emoji
    papirus-icon-theme bibata-cursor-theme fontconfig
    network-manager network-manager-applet nm-connection-editor rfkill
    bluez blueman pavucontrol
    pipewire pipewire-audio pipewire-pulse wireplumber libspa-0.2-bluetooth
    thunar gvfs gvfs-backends gvfs-fuse brightnessctl lm-sensors upower pciutils
    jq imagemagick xdg-utils xdg-user-dirs xdg-desktop-portal xdg-desktop-portal-gtk
    lxpolkit libnotify-bin
    alacritty kitty firefox-esr fish eza curl git wget unzip fastfetch copyq mc vim
    btop cava easyeffects calf-plugins python3-pylatexenc"

BSPWM="xorg xinit xserver-xorg-input-libinput x11-xserver-utils x11-xkb-utils
    bspwm sxhkd polybar rofi dunst picom feh
    maim slop scrot i3lock-fancy xclip xss-lock xdotool"

SWAY="sway swaybg swayidle swaylock waybar wofi foot
    qt6-wayland qtwayland5 mako-notifier
    grim slurp wl-clipboard wf-recorder cliphist
    xdg-desktop-portal-wlr xwayland"

# Питание: на ноутбуках (есть BAT*) — TLP + tlp-pd, на ПК — PPD.
# tlp-pd есть только в trixie-backports, поэтому бэкпорты включаем
# только на ноутбуках.
if compgen -G '/sys/class/power_supply/BAT*' >/dev/null; then
    POWER="tlp tlp-pd tlp-rdw"
    POWER_OLD="power-profiles-daemon"
    BACKPORTS=1
else
    POWER="power-profiles-daemon"
    POWER_OLD="tlp tlp-rdw tlp-pd"
    BACKPORTS=0
fi

SESSIONS=""
SYSTEM_CFG=0
ADD_INPUT=0
case "${1:-}" in
    "")
        MODE=all
        PKGS="$COMMON $BSPWM $SWAY"
        SESSIONS=--both
        SYSTEM_CFG=1
        ADD_INPUT=1
        ;;
    --common)
        MODE=common
        PKGS="$COMMON"
        ;;
    --bspwm)
        MODE=bspwm
        PKGS="$COMMON $BSPWM"
        SESSIONS=--bspwm
        SYSTEM_CFG=1
        ;;
    --sway)
        MODE=sway
        PKGS="$COMMON $SWAY"
        SESSIONS=--sway
        SYSTEM_CFG=1
        ADD_INPUT=1
        ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
esac

echo "=== dotfiles: $MODE ==="
echo "Repository: $DOTFILES"
echo "User: $USER"
echo ""

# 1. Линковка всех конфигов — до любых установок.
echo "[1/6] Linking configs..."
bash "$DOTFILES/scripts/link.sh"

# 2. Пользовательские бинарники (без sudo).
echo "[2/6] Installing Neovim, tree-sitter and font..."
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/fonts"
if [ ! -f "$HOME/.local/bin/nvim" ]; then
    wget -q --show-progress \
        https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage \
        -O "$HOME/.local/bin/nvim"
    chmod +x "$HOME/.local/bin/nvim"
fi
if [ ! -x "$HOME/.local/bin/tree-sitter" ]; then
    tmp=$(mktemp /tmp/tree-sitter-XXXXXX.gz)
    wget -q --show-progress \
        https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz \
        -O "$tmp"
    gunzip -f "$tmp"
    install -m 755 "${tmp%.gz}" "$HOME/.local/bin/tree-sitter"
    rm -f "${tmp%.gz}"
fi
if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    tmp=$(mktemp /tmp/JetBrainsMono-XXXXXX.zip)
    wget -q --show-progress \
        https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.zip \
        -O "$tmp"
    unzip -q "$tmp" -d "$HOME/.local/share/fonts"
    rm -f "$tmp"
    fc-cache -f "$HOME/.local/share/fonts" >/dev/null
fi

# 3. Пакеты — одной командой.
echo "[3/6] Installing packages..."
sudo -v || { echo "sudo required" >&2; exit 1; }

# На ноутбуке нужен tlp-pd из trixie-backports (если ещё не подключён).
if [ "$BACKPORTS" = 1 ] && ! grep -rqsE '^(deb .*trixie-backports|Suites:.*trixie-backports)' \
    /etc/apt/sources.list /etc/apt/sources.list.d/; then
    echo "  repo:   trixie-backports (tlp-pd)"
    echo 'deb http://deb.debian.org/debian trixie-backports main contrib non-free-firmware' \
        | sudo tee /etc/apt/sources.list.d/trixie-backports.list >/dev/null
fi

sudo apt update
sudo apt purge -y $POWER_OLD 2>/dev/null || true
sudo apt install -y $PKGS
if [ "$BACKPORTS" = 1 ]; then
    sudo apt install -y -t trixie-backports $POWER
else
    sudo apt install -y $POWER
fi

# Sway: группа input для индикаторов Caps/Num Lock.
if [ "$ADD_INPUT" = 1 ]; then
    sudo usermod -aG input "$USER"
fi

# Сессии Sway/BSPWM в дисплей-менеджере.
if [ -n "$SESSIONS" ]; then
    bash "$DOTFILES/scripts/additional/install-session.sh" "$SESSIONS"
fi

# Flathub и запуск выбранного демона питания.
sudo flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
if [ "$BACKPORTS" = 1 ]; then
    sudo systemctl enable --now tlp tlp-pd 2>/dev/null || true
else
    sudo rm -f /etc/sudoers.d/tlp
    sudo systemctl enable --now power-profiles-daemon 2>/dev/null || true
fi

# 4. Yazi — официальный apt-репозиторий и зависимости.
echo "[4/6] Yazi..."
bash "$DOTFILES/scripts/additional/install-yazi.sh"

# 5. Системные правки.
echo "[5/6] System configs..."
if [ "$SYSTEM_CFG" = 1 ]; then
    sudo "$DOTFILES/scripts/system.sh"
fi

# 6. Fish/Tide.
echo "[6/6] Fisher and Tide..."
fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher" 2>/dev/null || true
fish -c "fisher install IlanCosman/tide@v6" 2>/dev/null || true

echo ""
echo "Done."
