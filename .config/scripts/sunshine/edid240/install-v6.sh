#!/bin/sh
# Install v6 EDID (v5 + exact 60 Hz for 1200p/1600p + 30 Hz for all six resolutions) for DP-0, keeping v5 as a backup.
set -eu
HERE=$(dirname "$(readlink -f "$0")")
DST=/etc/X11/edid/virtual-display-240.bin
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
cp -a "$DST" "$DST.bak-v5"
install -m 644 "$HERE/v6.bin" "$DST"
cmp "$HERE/v6.bin" "$DST" && echo "installed v6; backup: $DST.bak-v5"
echo "Apply with: sudo systemctl restart sddm"
