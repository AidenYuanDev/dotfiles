#!/bin/bash
# 电池信息（swaync 控制中心的电量按钮用）
#   battery.sh label  输出「图标 百分比」
#   battery.sh icon   只输出图标（紧凑布局用；没有百分比，所以插着电也按电量选图标）
#   battery.sh show   弹通知：电量、状态、剩余时间、健康度（点击按钮）
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n 1)
[ -n "$bat" ] || { echo 󰂑; exit 0; }
cap=$(<"$bat/capacity")
status=$(<"$bat/status")

if [ "$status" = Charging ]; then icon=󰂄
elif [ "$1" != icon ] && [ "$(cat /sys/class/power_supply/A*/online 2>/dev/null | head -n 1)" = 1 ]; then icon=󰚥
else
  icons=(󰂎 󰁺 󰁻 󰁼 󰁽 󰁾 󰁿 󰂀 󰂁 󰂂 󰁹)
  icon=${icons[cap / 10]}
fi

case "${1:-label}" in
  label) echo "$icon $cap%" ;;
  icon)  echo "$icon" ;;
  show)
    case $status in
      Charging) s=充电中 ;; Discharging) s=使用电池 ;; Full) s=已充满 ;;
      "Not charging") s=已接电源，未充电 ;; *) s=$status ;;
    esac
    body=$s
    info=$(LC_ALL=C upower -i "$(upower -e | grep -m 1 BAT)" 2>/dev/null)
    t=$(sed -nE 's/^ *time to (empty|full): *//p' <<<"$info" | sed 's/hours\?/小时/; s/minutes\?/分钟/')
    if [ -n "$t" ]; then
      [ "$status" = Charging ] && body+="，约 $t后充满" || body+="，约剩 $t"
    fi
    health=$(awk '$1 == "capacity:" { printf "%d", $2 }' <<<"$info")
    [ -n "$health" ] && body+=$'\n'"电池健康度 $health%"
    notify-send -a 电池 -h string:x-canonical-private-synchronous:battery "$icon 电量 $cap%" "$body" ;;
esac
