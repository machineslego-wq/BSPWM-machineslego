#!/bin/bash
# =========================================================
# system.sh — правки в /etc, запускать через sudo
# =========================================================
# touchpad и мышь (X11/XWayland), NetworkManager managed=true, сон по крышке.
# Файлы пишутся как есть; старые копии — в /etc/dotfiles-backup-*.
# /etc/network/interfaces не трогается: там сток Debian.
# =========================================================

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "Run with sudo: sudo ./scripts/system.sh" >&2
    exit 1
fi

BACKUP="/etc/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"

for f in \
    /etc/X11/xorg.conf.d/30-touchpad.conf \
    /etc/X11/xorg.conf.d/30-mouse.conf \
    /etc/NetworkManager/conf.d/90-ifupdown-managed.conf \
    /etc/systemd/logind.conf.d/10-lid-suspend.conf; do
    if [ -f "$f" ]; then
        cp -a "$f" "$BACKUP/$(basename "$f")"
    fi
done

mkdir -p /etc/X11/xorg.conf.d
cat > /etc/X11/xorg.conf.d/30-touchpad.conf <<'EOF'
Section "InputClass"
    Identifier "touchpad"
    Driver "libinput"
    MatchIsTouchpad "on"
    Option "Tapping" "on"
    Option "TappingButtonMap" "lrm"
    Option "NaturalScrolling" "true"
    Option "DisableWhileTyping" "true"
    Option "ClickMethod" "clickfinger"
    Option "ScrollMethod" "twofinger"
EndSection
EOF

cat > /etc/X11/xorg.conf.d/30-mouse.conf <<'EOF'
# Как в GNOME: плоский профиль ускорения, скорость 0.0.
# Без этого libinput в X11 использует adaptive и мышь кажется быстрее.
Section "InputClass"
    Identifier "mouse"
    Driver "libinput"
    MatchIsPointer "on"
    Option "AccelProfile" "flat"
    Option "AccelSpeed" "0"
EndSection
EOF

mkdir -p /etc/NetworkManager/conf.d
cat > /etc/NetworkManager/conf.d/90-ifupdown-managed.conf <<'EOF'
# dotfiles: NetworkManager управляет интерфейсами из /etc/network/interfaces
[ifupdown]
managed=true
EOF
systemctl reload NetworkManager || true

mkdir -p /etc/systemd/logind.conf.d
rm -f /etc/systemd/logind.conf.d/10-lid-lock.conf
cat > /etc/systemd/logind.conf.d/10-lid-suspend.conf <<'EOF'
# dotfiles: сон при закрытии крышки, экран блокируется через xss-lock
[Login]
HandleLidSwitch=suspend
HandleLidSwitchExternalPower=suspend
HandleLidSwitchDocked=ignore
EOF
systemctl kill -s HUP systemd-logind || true

echo "System configs written. Backup: $BACKUP"
