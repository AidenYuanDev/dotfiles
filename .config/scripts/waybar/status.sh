#!/bin/bash
# waybar 状态抽屉的入口图标：平时是普通颜色；内存、温度、电量有一项过线就变黄/变红，悬停看是哪一项
warn=(); crit=()

mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)
(( mem >= 85 )) && crit+=("内存 ${mem}%") || { (( mem >= 75 )) && warn+=("内存 ${mem}%"); }

cpu=$(( $(cat /sys/devices/platform/coretemp.0/hwmon/hwmon*/temp1_input) / 1000 ))
(( cpu >= 90 )) && crit+=("CPU ${cpu}°C")

gpu=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | awk '{printf "%d", $1 + 0.5}')
[ -n "$gpu" ] && (( gpu >= 85 )) && crit+=("显卡 ${gpu}°C")

bat=$(cat /sys/class/power_supply/BAT0/capacity); st=$(cat /sys/class/power_supply/BAT0/status)
if [ "$st" = Discharging ]; then
  (( bat <= 15 )) && crit+=("电量 ${bat}%") || { (( bat <= 30 )) && warn+=("电量 ${bat}%"); }
fi

if   (( ${#crit[@]} )); then class=critical
elif (( ${#warn[@]} )); then class=warning
else class=""; fi
all=("${crit[@]}" "${warn[@]}")
if (( ${#all[@]} )); then tip=$(printf '%s\\n' "${all[@]}"); tip=${tip%\\n}; else tip="一切正常（点击展开）"; fi
printf '{"text":"󰕮","tooltip":"%s","class":"%s"}\n' "$tip" "$class"
