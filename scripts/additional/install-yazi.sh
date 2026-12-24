#!/bin/bash
# ==========================================================
# install-yazi.sh — Yazi из официального apt-репозитория
# ==========================================================
# Ставит yazi и зависимости для превью и поиска. Можно
# запускать отдельно, без полного install.sh.
# ==========================================================

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [ -n "${SUDO_USER:-}" ]; then
    REAL_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
    REAL_HOME=$HOME
fi

echo "=== Yazi: apt repo and dependencies ==="
sudo -v || { echo "sudo required" >&2; exit 1; }

# В Debian 13 пакета yazi нет — официальный репозиторий проекта.
curl -fsSL https://yazi-rs.github.io/builds/yazi-keyring.gpg \
    | sudo tee /usr/share/keyrings/yazi-keyring.gpg >/dev/null

echo 'deb [signed-by=/usr/share/keyrings/yazi-keyring.gpg] https://yazi-rs.github.io/builds/ stable main' \
    | sudo tee /etc/apt/sources.list.d/yazi.list >/dev/null

sudo apt update
sudo apt install -y \
    yazi glow feh nsxiv \
    ffmpegthumbnailer poppler-utils \
    fd-find fzf zoxide bat ripgrep \
    7zip ffmpeg imagemagick jq wl-clipboard xclip

# В Debian бинарник fd называется fdfind, а Yazi ищет fd.
if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
    mkdir -p "$REAL_HOME/.local/bin"
    ln -sf "$(command -v fdfind)" "$REAL_HOME/.local/bin/fd"
    echo "  link: $REAL_HOME/.local/bin/fd -> $(command -v fdfind)"
fi

mkdir -p "$REAL_HOME/.local/bin"
ln -sf "$DOTFILES/local/bin/wine-exe" \
    "$REAL_HOME/.local/bin/wine-exe"
chmod +x "$DOTFILES/local/bin/wine-exe"

if yazi --version >/dev/null 2>&1; then
    echo "Yazi installed."
else
    echo "Yazi not found after install" >&2
    exit 1
fi
