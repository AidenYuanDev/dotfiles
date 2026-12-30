#!/bin/bash
# 按屏幕大小选 swaync 控制中心的布局，生成 $XDG_RUNTIME_DIR/swaync/config.json（swaync 读这份，见 swaync.service.d）
#   逻辑高度 ≥ 900：完整版，用 ~/.config/swaync/config.json
#   逻辑高度 < 900（手机串流，约 600）：紧凑版，快捷按钮排成一行、去掉媒体卡片，给通知列表留地方
# 两种布局都会把当前电量写进电量按钮（命令里带 battery.sh 的那个）；紧凑版放不下百分比，只显示图标
# 调用时机：swaync 启动前（ExecStartPre）、打开控制中心前（swaync-panel.sh）、Sunshine 连接/断开（do-command / undo-command）
# 改了 ~/.config/swaync/config.json 后也要跑一次（或 systemctl --user restart swaync）
src=~/.config/swaync/config.json
run=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
out=$run/swaync/config.json
mkdir -p "$run/swaync"

# 串流中：状态文件 "WxH@FPS SCALE"（do-command 写入），逻辑高度 = 短边 / 缩放；没在串流就是笔记本内屏，用完整版
logical_h=9999
if read -r mode scale < "$run/hypr-sunshine-mode" 2>/dev/null; then
  logical_h=$(awk -v m="$mode" -v s="${scale:-1.25}" 'BEGIN {
    split(m, a, "[x@]"); short = (a[1] < a[2]) ? a[1] : a[2]; printf "%d", short / s }')
fi

set_battery='(."widget-config"."buttons-grid".actions[] | select(.command | contains("battery.sh")).label) = $bat'

if [ "$logical_h" -lt 900 ]; then
  layout=compact
  jq --arg bat "$(~/.config/scripts/battery.sh icon)" '.widgets -= ["mpris"]
      | ."widget-config"."buttons-grid"."buttons-per-row" = (."widget-config"."buttons-grid".actions | length)
      | '"$set_battery" \
    "$src" > "$out.tmp"
else
  layout=full
  jq --arg bat "$(~/.config/scripts/battery.sh label)" "$set_battery" "$src" > "$out.tmp"
fi

# 布局和电量都没变就不打扰 swaync
if cmp -s "$out.tmp" "$out"; then rm -f "$out.tmp"; exit 0; fi
mv "$out.tmp" "$out"
echo "swaync 布局：$layout（逻辑高度 $logical_h）"

# swaync 在跑就重载配置（启动前由 ExecStartPre 调用时它还没起来，跳过）
pgrep -x swaync >/dev/null && swaync-client -R >/dev/null 2>&1
exit 0
