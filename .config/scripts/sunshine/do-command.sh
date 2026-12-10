#!/bin/bash
# Sunshine 连接（global_prep_cmd do）：建 headless 输出 SUNSHINE，按客户端分辨率/帧率设置，关掉内屏（工作区自动搬到 SUNSHINE）。
# 模式和缩放写进状态文件（"WxH@FPS SCALE"），由 ~/.config/hypr/modules/monitors.lua 读取，这样串流期间重载配置也不会把内屏开回来。
state="$XDG_RUNTIME_DIR/hypr-sunshine-mode"
w=${SUNSHINE_CLIENT_WIDTH:-1920}
h=${SUNSHINE_CLIENT_HEIGHT:-1080}
fps=${SUNSHINE_CLIENT_FPS:-60}

# 指定某个分辨率的缩放（优先于下面的自动计算），想调哪台设备就加一行
case "${w}x${h}" in
  2752x2064) want=1.333 ;;   # iPad 13"：自动算是 1.6，偏大
  *) want= ;;
esac

# 自动计算：没有设备尺寸信息，只能按分辨率猜
#   手机（长宽比 ≥ 1.9）：短边 / 600，大约是 2～3 倍
#   其他：让逻辑高度（短边）大约是 1290，不小于 1（1080p/1440p 显示器 → 1，iPad 13" → 1.6）
# 然后挑一个能让逻辑宽高都是整数、且离目标最近的值（Hyprland 只接受这种缩放，否则会自己改）
scale=$(awk -v w="$w" -v h="$h" -v want="$want" 'BEGIN {
  long = (w > h) ? w : h; short = (w > h) ? h : w
  if (want == "") {
    if (long / short >= 1.9) want = short / 600
    else want = short / 1290
    if (want < 1) want = 1
  }
  # 先在常见缩放里挑；离目标都超过 0.25 才退到 1/120 细步长
  n = split("120 144 150 160 180 192 200 210 240 270 288 300 360", nice, " ")
  best = 1; bestd = 1e9
  for (i = 1; i <= n; i++) try(nice[i] / 120)
  if (bestd > 0.25) for (k = 120; k <= 360; k++) try(k / 120)
  printf "%.6g\n", best
}
function try(s,   lw, lh, d) {
  lw = w / s; lh = h / s
  if (lw - int(lw + 0.5) > 0.01 || int(lw + 0.5) - lw > 0.01) return
  if (lh - int(lh + 0.5) > 0.01 || int(lh + 0.5) - lh > 0.01) return
  d = (s > want) ? s - want : want - s
  if (d < bestd) { bestd = d; best = s }
}')

echo "${w}x${h}@${fps} ${scale}" > "$state"

hyprctl -j monitors all | jq -e '.[] | select(.name == "SUNSHINE")' >/dev/null \
  || hyprctl output create headless SUNSHINE
hyprctl reload

# 控制中心按串流屏幕的逻辑高度切换布局（手机 → 紧凑版）
~/.config/scripts/swaync-layout.sh

asusctl leds set off
