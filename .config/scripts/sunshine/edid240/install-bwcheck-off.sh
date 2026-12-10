#!/bin/sh
# Turn off the DisplayPort bandwidth check for DP-0 (virtual display) only; other outputs keep the old ModeValidation.
set -eu
CONF=/etc/X11/xorg.conf.d/30-virtual-display.conf
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 1; }
OLD='Option         "ModeValidation" "AllowNonEdidModes,NoMaxPClkCheck,NoEdidMaxPClkCheck,NoMaxSizeCheck"'
NEW='Option         "ModeValidation" "AllowNonEdidModes,NoMaxPClkCheck,NoEdidMaxPClkCheck,NoMaxSizeCheck; DP-0: AllowNonEdidModes,NoMaxPClkCheck,NoEdidMaxPClkCheck,NoMaxSizeCheck,NoDisplayPortBandwidthCheck"'
grep -qF "$OLD" "$CONF" || { echo "ModeValidation line not as expected, nothing changed"; exit 1; }
cp -a "$CONF" "$CONF.bak-before-bwcheck-off"
OLD="$OLD" NEW="$NEW" python3 -c 'import os,sys; p=sys.argv[1]; s=open(p).read(); open(p,"w").write(s.replace(os.environ["OLD"],os.environ["NEW"],1))' "$CONF"
grep -n ModeValidation "$CONF"
echo "backup: $CONF.bak-before-bwcheck-off"
echo "Apply with: sudo systemctl restart sddm"
