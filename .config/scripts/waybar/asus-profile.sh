#!/bin/bash
# waybar 性能模式模块（asusctl）
#   无参数：输出 waybar 的 JSON
#   next：切到下一个模式，发通知并刷新 waybar（点击模块 / Alt+F3）
#   show：只发通知显示当前模式（Alt+F2）
name() {
  case $1 in
    Quiet) echo 静音;; Balanced) echo 平衡;; Performance) echo 性能;; *) echo "$1";;
  esac
}
get() { asusctl profile get | sed -n 's/^Active profile: //p'; }

case "${1:-}" in
  next|show)
    [ "$1" = next ] && asusctl profile next >/dev/null && pkill -RTMIN+8 -x waybar
    notify-send -a 性能模式 -h string:x-canonical-private-synchronous:asus-profile "性能模式：$(name "$(get)")"
    exit 0;;
esac

p=$(get)
case $p in
  Quiet) icon=󰾆;; Balanced) icon=󰾅;; Performance) icon=󰓅;; *) icon=󰾅;;
esac
printf '{"text":"%s","tooltip":"性能模式：%s（点击切换）","class":"%s"}\n' "$icon" "$(name "$p")" "${p,,}"
