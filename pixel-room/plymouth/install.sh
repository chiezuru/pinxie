#!/usr/bin/env bash
# Boot splash (run with sudo). Installs plymouth + the bunny theme, adds the initramfs hook and
# "quiet splash" on the Arch GRUB entry. GRUB's timeout, theme and other entries are not touched.
# Undo: put the *.before-plymouth files back and run mkinitcpio -P. Skip once: remove "splash" with e in GRUB.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
keep() { [ -e "$1.before-plymouth" ] || cp -p "$1" "$1.before-plymouth"; }
pacman -Q plymouth >/dev/null 2>&1 || pacman -S --noconfirm --needed plymouth
install -d /usr/share/plymouth/themes/bunny
install -m644 "$HERE"/bunny/* /usr/share/plymouth/themes/bunny/
plymouth-set-default-theme bunny
if ! grep -qE '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf; then
    keep /etc/mkinitcpio.conf
    sed -i -E '/^HOOKS=/ s/\b(udev|systemd)\b/\1 plymouth/' /etc/mkinitcpio.conf
fi
grep '^HOOKS=' /etc/mkinitcpio.conf
for f in /etc/grub.d/40_custom /boot/grub/grub.cfg; do
    grep -qE '^\s*linux\s+/vmlinuz-linux .*\bsplash\b' "$f" && continue
    case $f in *40_custom) b=/etc/default/40_custom.before-plymouth; [ -e $b ] || cp -p "$f" $b;; *) keep "$f";; esac
    sed -i -E '/^\s*linux\s+\/vmlinuz-linux /{/\bsplash\b/! s/\s*$/ quiet loglevel=3 splash/}' "$f"
done
grep -nE '^\s*linux\s|timeout=' /boot/grub/grub.cfg
mkinitcpio -P
echo DONE
