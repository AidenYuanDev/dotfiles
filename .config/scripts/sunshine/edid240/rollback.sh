#!/bin/sh
# Undo install.sh: restore the xorg config and remove the test EDID.
set -eu
CONF=/etc/X11/xorg.conf.d/30-virtual-display.conf
BACKUP=$CONF.bak-before-dp1-test
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
[ -f "$BACKUP" ] || { echo "no backup at $BACKUP"; exit 1; }
cp -a "$BACKUP" "$CONF" && rm -f "$BACKUP" /etc/X11/edid/virtual-test240.bin
echo "restored $CONF; reboot or run: sudo systemctl restart sddm"
