#!/bin/bash
# Sunshine 断开（global_prep_cmd undo）：删状态文件 → 重载（内屏回来）→ 删 headless 输出（工作区搬回内屏）→ 锁屏
rm -f "$XDG_RUNTIME_DIR/hypr-sunshine-mode"
hyprctl reload
~/.config/scripts/swaync-layout.sh   # 控制中心恢复完整版
sleep 1
hyprctl output remove SUNSHINE

asusctl leds set off
loginctl lock-session
