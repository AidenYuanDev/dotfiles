#!/bin/sh
# Install v5 EDID (v4 + 2752x2064@60) for DP-0, keeping v4 as a backup.
set -eu
HERE=$(dirname "$(readlink -f "$0")")
DST=/etc/X11/edid/virtual-display-240.bin
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
cp -a "$DST" "$DST.bak-v4"
install -m 644 "$HERE/v5.bin" "$DST"
cmp "$HERE/v5.bin" "$DST" && echo "installed v5; backup: $DST.bak-v4"
echo "Apply with: sudo systemctl restart sddm"
