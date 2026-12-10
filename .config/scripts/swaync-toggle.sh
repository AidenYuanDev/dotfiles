#!/bin/bash
# swaync 控制中心的开关按钮（swaync 自己解析命令行，嵌套引号会出错，所以逻辑放在这里）
#   swaync-toggle.sh wifi|bt         按 $SWAYNC_TOGGLE_STATE 开/关
#   swaync-toggle.sh wifi|bt status  输出 true/false，给 update-command 用
case "$1" in
  wifi)
    if [ "$2" = status ]; then [ "$(nmcli radio wifi)" = enabled ] && echo true || echo false
    elif [ "$SWAYNC_TOGGLE_STATE" = true ]; then nmcli radio wifi on
    else nmcli radio wifi off; fi ;;
  bt)
    if [ "$2" = status ]; then bluetoothctl show | grep -q 'Powered: yes' && echo true || echo false
    elif [ "$SWAYNC_TOGGLE_STATE" = true ]; then bluetoothctl power on >/dev/null
    else bluetoothctl power off >/dev/null; fi ;;
esac
