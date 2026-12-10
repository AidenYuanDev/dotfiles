#!/bin/sh
# Install v7 EDID (v6 + 2752x2064@240, ~1578 MHz) for DP-0, keeping v6 as a backup.
# The 240 Hz iPad mode only passes with NoDisplayPortBandwidthCheck on DP-0 (install-bwcheck-off.sh).
set -eu
HERE=$(dirname "$(readlink -f "$0")")
DST=/etc/X11/edid/virtual-display-240.bin
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
cp -a "$DST" "$DST.bak-v6"
install -m 644 "$HERE/v7.bin" "$DST"
cmp "$HERE/v7.bin" "$DST" && echo "installed v7; backup: $DST.bak-v6"
echo "Apply with: sudo systemctl restart sddm"
