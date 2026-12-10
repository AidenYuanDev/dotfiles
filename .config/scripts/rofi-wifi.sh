#!/bin/bash
# Wi-Fi 菜单（NetworkManager）：列出附近网络，选中即连接；没保存过的加密网络用 rofi 输入密码
theme=~/.config/rofi/launchers/type-7/style-5.rasi
menu() { rofi -dmenu -i -theme "$theme" -location 0 "$@"; }
notify() { notify-send -a Wi-Fi -h string:x-canonical-private-synchronous:wifi "$@"; }

if [ "$(nmcli radio wifi)" != enabled ]; then
  printf '󰤨  开启 Wi-Fi\n' | menu -p Wi-Fi >/dev/null || exit 0
  nmcli radio wifi on && notify "Wi-Fi 已开启"
  exit 0
fi

# 字段：正在用 : 信号 : 加密 : SSID（-t 模式下 SSID 里的冒号被转义成 \:）；同名网络只留信号最强的
mapfile -t nets < <(nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list --rescan auto |
  sed -E 's/^([^:]*):([^:]*):([^:]*):(.*)$/\2\t\1\t\3\t\4/; s/\\:/:/g' |
  awk -F'\t' '$4 != "" && !seen[$4]++' )

lines=("󰖪  关闭 Wi-Fi")
for n in "${nets[@]}"; do
  IFS=$'\t' read -r signal inuse sec ssid <<<"$n"
  if   [ "$signal" -ge 75 ]; then icon=󰤨
  elif [ "$signal" -ge 50 ]; then icon=󰤥
  elif [ "$signal" -ge 25 ]; then icon=󰤢
  else icon=󰤟; fi
  mark=""; [ -n "$sec" ] && [ "$sec" != "--" ] && mark=" 󰌾"
  [ "$inuse" = "*" ] && mark="$mark  (已连接)"
  lines+=("$icon  $ssid$mark")
done

i=$(printf '%s\n' "${lines[@]}" | menu -p Wi-Fi -format i) || exit 0
[ -z "$i" ] && exit 0
if [ "$i" = 0 ]; then
  nmcli radio wifi off && notify "Wi-Fi 已关闭"
  exit 0
fi

IFS=$'\t' read -r signal inuse sec ssid <<<"${nets[$((i - 1))]}"
[ "$inuse" = "*" ] && exit 0

if nmcli -t -f NAME connection show | grep -Fxq -- "$ssid"; then
  out=$(nmcli connection up id "$ssid" 2>&1)
elif [ -n "$sec" ] && [ "$sec" != "--" ]; then
  pw=$(menu -p "$ssid 的密码" -password </dev/null) || exit 0
  out=$(nmcli dev wifi connect "$ssid" password "$pw" 2>&1)
else
  out=$(nmcli dev wifi connect "$ssid" 2>&1)
fi
if [ $? -eq 0 ]; then notify "已连接到 $ssid"; else notify -u critical "连接 $ssid 失败" "$out"; fi
