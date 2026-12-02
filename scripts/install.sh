#!/bin/bash
# ==========================================================
# install.sh — линковка дотфайлов, пакеты и правки /etc
# ==========================================================
#   ./scripts/install.sh --common   общие дотфайлы
#   ./scripts/install.sh --bspwm    common + X11
#   ./scripts/install.sh --sway     common + Wayland (install-sway.sh)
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
  --sway     common + Sway (пакеты Sway ставит install-sway.sh)
EOF
}

case "${1:-}" in
    --common) LISTS=(common) ;;
    --bspwm)  LISTS=(common bspwm) ;;
    --sway)   LISTS=(common) ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
esac

echo "=== dotfiles: ${1#--} ==="
echo "Repository: $DOTFILES"
echo "User: $REAL_USER"
echo ""

# 1. Линковка конфигов — до любых установок.
echo "[1/5] Linking configs..."
env HOME="$REAL_HOME" bash "$DOTFILES/scripts/link.sh"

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

# 3. Пакеты.
echo "[3/5] Installing packages..."
sudo -v || { echo "sudo required" >&2; exit 1; }
sudo apt update

install_list() {
    local file="$1" pkg
    while IFS= read -r pkg || [ -n "$pkg" ]; do
        [[ -z "$pkg" || "$pkg" =~ ^# ]] && continue
        if dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q 'install ok installed'; then
            echo "  already: $pkg"
        else
            echo "  install: $pkg"
            sudo apt install -y "$pkg"
        fi
    done < "$file"
}

for list in "${LISTS[@]}" apt-system; do
    echo "  -> requirements/$list.txt"
    install_list "$DOTFILES/requirements/$list.txt"
done

# Sway-пакеты ставит отдельный скрипт (он же добавляет группу input).
if [ "$1" = --sway ]; then
    bash "$DOTFILES/scripts/install-sway.sh"
fi

# TLP конфликтует с PPD; Flathub и PPD — из apt-system.txt.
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
