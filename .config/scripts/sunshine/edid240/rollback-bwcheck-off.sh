#!/bin/sh
set -eu
CONF=/etc/X11/xorg.conf.d/30-virtual-display.conf
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
cp -a "$CONF.bak-before-bwcheck-off" "$CONF"
grep -n ModeValidation "$CONF"
echo "restored; apply with: sudo systemctl restart sddm"
