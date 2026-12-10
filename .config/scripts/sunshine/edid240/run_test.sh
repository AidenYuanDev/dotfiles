#!/bin/bash
# Usage: run_test.sh <edid.bin> <modevalidation-string> <label>
# Installs the EDID as DP-0's CustomEDID, sets ModeValidation, restarts SDDM,
# then lists DP-0 modes and tries to apply the interesting ones.
set -u
EDID=$1; MV=$2; LABEL=$3
C=/etc/X11/xorg.conf.d/30-virtual-display.conf
S() { printf 'root\n' | sudo -S -p '' "$@"; }

S install -m 644 "$EDID" /etc/X11/edid/virtual-test240.bin
S sed -i "s|^\(\s*Option\s*\"ModeValidation\"\s*\).*|\1\"$MV\"|" $C
S sed -i 's|"DP-0:/etc/X11/edid/[^"]*"|"DP-0:/etc/X11/edid/virtual-test240.bin"|' $C
echo "== $LABEL"; grep Option $C

S systemctl restart sddm
for i in $(seq 1 40); do pgrep -x bspwm >/dev/null && break; sleep 1; done
pgrep -x bspwm >/dev/null || { echo "X/bspwm did not come up"; exit 2; }
sleep 3
export DISPLAY=:0
echo "-- DP-0 modes at >=120 Hz"
timeout 10 xrandr | sed -n '/^DP-0/,/^DP-1/p' | grep -E '(1[12][0-9]|2[34][0-9])\.[0-9]+'
echo "-- apply test"
since=$(date '+%F %T')
for m in "1920x1080 240" "2560x1440 240" "1920x1200 240" "2560x1600 240" "2560x1600 120" "2752x2064 120" "1920x1080 120"; do
  set -- $m
  if timeout 10 xrandr --output DP-0 --mode $1 --rate $2 --pos 2561x1601 2>/tmp/xr.err; then
    sleep 2
    cur=$(timeout 5 xrandr | sed -n '/^DP-0/,/^DP-1/p' | grep '\*' | awk '{print $1}')
    rate=$(timeout 5 xrandr | sed -n '/^DP-0/,/^DP-1/p' | grep -o '[0-9.]*\*' )
    echo "$m -> OK (now $cur @ $rate)"
  else
    echo "$m -> FAIL: $(head -1 /tmp/xr.err)"
  fi
done
timeout 10 xrandr --output DP-0 --off; bspc monitor DP-0 --remove 2>/dev/null
echo "-- kernel messages"
journalctl -k --since "$since" --no-pager | grep -i 'nvidia' | tail -5
echo "-- Xorg rejections for 2560x1600"
grep -A3 '2560x1600' ~/.local/share/xorg/Xorg.0.log | grep -i 'reject' | sort | uniq -c | head
