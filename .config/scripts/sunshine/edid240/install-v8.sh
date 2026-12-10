#!/bin/sh
# Install v8 EDID (v6 + 2752x2064@200, ~1288 MHz) for DP-0, keeping v7 as a backup.
# The 200 Hz iPad mode needs NoDisplayPortBandwidthCheck on DP-0 (install-bwcheck-off.sh).
# 240 Hz (v7) was dropped: it exceeds the per-head hardware limit (~1340 MHz) even with all checks off.
set -eu
HERE=$(dirname "$(readlink -f "$0")")
DST=/etc/X11/edid/virtual-display-240.bin
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
cp -a "$DST" "$DST.bak-v7"
install -m 644 "$HERE/v8.bin" "$DST"
cmp "$HERE/v8.bin" "$DST" && echo "installed v8; backup: $DST.bak-v7"
echo "Apply with: sudo systemctl restart sddm"
