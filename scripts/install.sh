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

COMMON="libfuse2t64 qt5-gtk-platformtheme qt6-gtk-platformtheme
    fonts-jetbrains-mono fonts-font-awesome fonts-noto-color-emoji
    papirus-icon-theme bibata-cursor-theme fontconfig
    network-manager nm-connection-editor rfkill
    bluez blueman pavucontrol-qt
    pipewire pipewire-audio pipewire-pulse wireplumber libspa-0.2-bluetooth
    thunar gvfs gvfs-backends gvfs-fuse brightnessctl lm-sensors upower pciutils
    jq imagemagick xdg-utils xdg-user-dirs xdg-desktop-portal xdg-desktop-portal-gtk
    lxpolkit libnotify-bin
    alacritty firefox-esr fish eza curl git wget unzip fastfetch copyq mc vim
    btop cava easyeffects calf-plugins"

BSPWM="xorg xinit xserver-xorg-input-libinput x11-xserver-utils x11-xkb-utils
    bspwm sxhkd polybar rofi dunst picom feh
    maim slop scrot i3lock-fancy xclip xss-lock xdotool"

SWAY="sway swaybg swayidle swaylock waybar wofi foot
    qt6-wayland qtwayland5 mako-notifier
    grim slurp wl-clipboard swappy wf-recorder cliphist
    xdg-desktop-portal xdg-desktop-portal-wlr xdg-desktop-portal-gtk
    xwayland lxpolkit"

SYSTEM="power-profiles-daemon flatpak"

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
echo "[1/5] Linking configs..."
env HOME="$REAL_HOME" bash "$DOTFILES/scripts/link.sh" "$LINK"

# 2. Пользовательские бинарники (без sudo).
echo "[2/5] Installing Neovim, tree-sitter and font..."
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
echo "[3/5] Installing packages..."
sudo -v || { echo "sudo required" >&2; exit 1; }
sudo apt update
sudo apt install -y $PKGS

# Sway: группа input для индикаторов Caps/Num Lock и сессия GDM.
if [ "$1" = --sway ]; then
    sudo usermod -aG input "$REAL_USER"
    sudo mkdir -p /usr/share/wayland-sessions
    sudo tee /usr/share/wayland-sessions/sway-session.desktop >/dev/null <<EOF
[Desktop Entry]
Name=Sway (dotfiles)
Comment=Sway with the dotfiles environment
Exec=$REAL_HOME/.local/bin/sway-session
Type=Application
DesktopNames=sway
EOF
    sudo chmod 644 /usr/share/wayland-sessions/sway-session.desktop
fi

# TLP конфликтует с PPD; Flathub и PPD — из $SYSTEM.
sudo apt purge -y tlp tlp-rdw 2>/dev/null || true
sudo rm -f /etc/sudoers.d/tlp
sudo flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true
sudo systemctl enable --now power-profiles-daemon 2>/dev/null || true

# 4. Системные правки.
echo "[4/5] System configs..."
if [ "$1" != --common ]; then
    sudo "$DOTFILES/scripts/system.sh"
fi

# 5. Fish/Tide.
echo "[5/5] Fisher and Tide..."
fish -c "curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher" 2>/dev/null || true
fish -c "fisher install IlanCosman/tide@v6" 2>/dev/null || true

echo ""
echo "Done."
