#!/bin/bash
# Sunshine 连接（global_prep_cmd do）：建 headless 输出 SUNSHINE，按客户端分辨率/帧率设置，关掉内屏（工作区自动搬到 SUNSHINE）。
# 模式写进状态文件，由 ~/.config/hypr/modules/monitors.lua 读取，这样串流期间重载配置也不会把内屏开回来。
state="$XDG_RUNTIME_DIR/hypr-sunshine-mode"
echo "${SUNSHINE_CLIENT_WIDTH:-1920}x${SUNSHINE_CLIENT_HEIGHT:-1080}@${SUNSHINE_CLIENT_FPS:-60}" > "$state"

hyprctl -j monitors all | jq -e '.[] | select(.name == "SUNSHINE")' >/dev/null \
  || hyprctl output create headless SUNSHINE
hyprctl reload

asusctl leds set off
