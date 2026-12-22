#!/bin/bash
# Installs the key helper for showcase mode (needs sudo): python-evdev, the helper, its service and polkit rule.
#   sudo ./install.sh [USER]       (USER: who may use it, default the one who ran sudo)
set -e
[ "$(id -u)" = 0 ] || { echo "run me with sudo"; exit 1; }
u=${1:-$SUDO_USER}; [ -n "$u" ] && id "$u" >/dev/null || { echo "who is it for? sudo ./install.sh USER"; exit 1; }
cd "$(dirname "$0")"
pacman -Q python-evdev >/dev/null 2>&1 || pacman -S --needed --noconfirm python-evdev
install -Dm644 cute-keys.py /usr/local/lib/cute-keys/cute-keys.py
sed "s/@USER@/$u/" cute-keys.service > /etc/systemd/system/cute-keys.service
sed "s/@USER@/$u/" 50-cute-keys.rules > /etc/polkit-1/rules.d/50-cute-keys.rules
chmod 644 /etc/systemd/system/cute-keys.service /etc/polkit-1/rules.d/50-cute-keys.rules
systemctl daemon-reload
echo "cute-keys is in place for $u (cute-showcase starts it)"
