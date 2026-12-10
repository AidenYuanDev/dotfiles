#!/bin/sh
# Add a test virtual display on DP-1 with the new 240 Hz EDID.
# DP-0 and its EDID file are left untouched.
set -eu
HERE=$(dirname "$(readlink -f "$0")")
CONF=/etc/X11/xorg.conf.d/30-virtual-display.conf
BACKUP=$CONF.bak-before-dp1-test

[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
grep -q 'virtual-test240' "$CONF" && { echo "already installed"; exit 0; }

cp -a "$CONF" "$BACKUP"
install -m 644 "$HERE/virtual-test240.bin" /etc/X11/edid/virtual-test240.bin

sed -i \
  -e 's|"ConnectedMonitor" "DP-2,DP-0"|"ConnectedMonitor" "DP-2,DP-0,DP-1"|' \
  -e 's|"CustomEDID" "DP-0:/etc/X11/edid/virtual-display.bin"|"CustomEDID" "DP-0:/etc/X11/edid/virtual-display.bin; DP-1:/etc/X11/edid/virtual-test240.bin"|' \
  -e '/"ModeValidation"/a\    Option         "ModeDebug" "true"' \
  "$CONF"

grep -q 'DP-1:/etc/X11/edid/virtual-test240.bin' "$CONF" || { cp -a "$BACKUP" "$CONF"; echo "edit failed, restored"; exit 1; }
echo "backup: $BACKUP"
echo "---- new $CONF ----"
cat "$CONF"
echo "Restart the X server to apply: reboot, or from a TTY run: sudo systemctl restart sddm"
