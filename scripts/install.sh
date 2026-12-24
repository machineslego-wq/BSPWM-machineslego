#!/bin/bash
# ==========================================================
# install.sh — линковка дотфайлов, пакеты и правки /etc
# ==========================================================
#   ./scripts/install.sh --common   общие дотфайлы
#   ./scripts/install.sh --bspwm    common + X11
#   ./scripts/install.sh --sway     common + Wayland
#
# Порядок: сначала link.sh, потом sudo apt install.
# ==========================================================

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -n "${SUDO_USER:-}" ]; then
    REAL_USER=$SUDO_USER
    REAL_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_USER=$USER
    REAL_HOME=$HOME
fi

usage() {
    cat <<'EOF'
Использование: ./scripts/install.sh --common|--bspwm|--sway

  --common   общие дотфайлы и пакеты (шелл, редакторы, GTK, приложения)
  --bspwm    common + BSPWM/X11
  --sway     common + Sway
EOF
}

COMMON="libfuse2t64 qt5ct qt6ct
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
    xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk
    xwayland lxpolkit"

# Питание: на ноутбуках (есть BAT*) — TLP + tlp-pd, на ПК — PPD для GNOME.
# tlp-pd есть только в trixie-backports, поэтому бэкпорты включаем
# только на ноутбуках; на ПК их не трогаем.
if compgen -G '/sys/class/power_supply/BAT*' >/dev/null; then
    POWER="tlp tlp-pd tlp-rdw"
    POWER_PURGE="power-profiles-daemon"
    NEED_BACKPORTS=1
else
    POWER="power-profiles-daemon"
    POWER_PURGE="tlp tlp-rdw tlp-pd"
    NEED_BACKPORTS=0
fi

SYSTEM="flatpak"

case "${1:-}" in
    --common) PKGS="$COMMON $SYSTEM"; LINK=common ;;
    --bspwm)  PKGS="$COMMON $BSPWM $SYSTEM"; LINK=bspwm ;;
    --sway)   PKGS="$COMMON $SWAY $SYSTEM"; LINK=sway ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
esac

echo "=== dotfiles: ${1#--} ==="
echo "Repository: $DOTFILES"
echo "User: $REAL_USER"
echo ""

# 1. Линковка конфигов — до любых установок.
echo "[1/6] Linking configs..."
env HOME="$REAL_HOME" bash "$DOTFILES/scripts/link.sh" "$LINK"

# 2. Пользовательские бинарники (без sudo).
echo "[2/6] Installing Neovim, tree-sitter and font..."
mkdir -p "$REAL_HOME/.local/bin" "$REAL_HOME/.local/share/fonts"
if [ ! -f "$REAL_HOME/.local/bin/nvim" ]; then
    wget -q --show-progress \
        https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage \
        -O "$REAL_HOME/.local/bin/nvim"
    chmod +x "$REAL_HOME/.local/bin/nvim"
fi
if [ ! -x "$REAL_HOME/.local/bin/tree-sitter" ]; then
    tmp=$(mktemp /tmp/tree-sitter-XXXXXX.gz)
    wget -q --show-progress \
        https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz \
        -O "$tmp"
    gunzip -f "$tmp"
    install -m 755 "${tmp%.gz}" "$REAL_HOME/.local/bin/tree-sitter"
    rm -f "${tmp%.gz}"
fi
if ! fc-list | grep -qi "JetBrainsMono Nerd Font"; then
    tmp=$(mktemp /tmp/JetBrainsMono-XXXXXX.zip)
    wget -q --show-progress \
        https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.zip \
        -O "$tmp"
    unzip -q "$tmp" -d "$REAL_HOME/.local/share/fonts"
    rm -f "$tmp"
    fc-cache -f "$REAL_HOME/.local/share/fonts" >/dev/null
fi

# 3. Пакеты — одной командой.
echo "[3/6] Installing packages..."
sudo -v || { echo "sudo required" >&2; exit 1; }

# На ноутбуке нужен tlp-pd из trixie-backports (если ещё не подключён).
if [ "$NEED_BACKPORTS" = 1 ] && ! grep -rqsE '^(deb .*trixie-backports|Suites:.*trixie-backports)' \
    /etc/apt/sources.list /etc/apt/sources.list.d/; then
    echo "  repo:   trixie-backports (tlp-pd)"
    echo 'deb http://deb.debian.org/debian trixie-backports main contrib non-free-firmware' \
        | sudo tee /etc/apt/sources.list.d/trixie-backports.list >/dev/null
fi

sudo apt update

# Удаляем конфликтующий демон питания до установки.
sudo apt purge -y $POWER_PURGE 2>/dev/null || true

sudo apt install -y $PKGS
if [ "$NEED_BACKPORTS" = 1 ]; then
    sudo apt install -y -t trixie-backports $POWER
else
    sudo apt install -y $POWER
fi

# Sway: группа input для индикаторов Caps/Num Lock.
if [ "$1" = --sway ]; then
    sudo usermod -aG input "$REAL_USER"
fi

# Сессия Sway/BSPWM в дисплей-менеджере.
if [ "$1" = --sway ] || [ "$1" = --bspwm ]; then
    bash "$DOTFILES/scripts/install-session.sh" "$1"
fi

# Flathub и запуск выбранного демона питания.
sudo flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
if [ "$NEED_BACKPORTS" = 1 ]; then
    sudo systemctl enable --now tlp tlp-pd 2>/dev/null || true
else
    sudo rm -f /etc/sudoers.d/tlp
    sudo systemctl enable --now power-profiles-daemon 2>/dev/null || true
fi

# 4. Yazi — официальный apt-репозиторий и зависимости.
echo "[4/6] Yazi..."
bash "$DOTFILES/scripts/install-yazi.sh"

# 5. Системные правки.
echo "[5/6] System configs..."
if [ "$1" != --common ]; then
    sudo "$DOTFILES/scripts/system.sh"
fi

# 6. Fish/Tide.
echo "[6/6] Fisher and Tide..."
fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher" 2>/dev/null || true
fish -c "fisher install IlanCosman/tide@v6" 2>/dev/null || true

echo ""
echo "Done."
