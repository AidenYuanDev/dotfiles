#!/bin/bash
# 统一配色的唯一入口：
#   theme.sh              用默认主色
#   theme.sh '#89b4fa'    换一个主色
#   theme.sh 壁纸.jpg     从图片取色（以后想跟壁纸走时用）
src=${1:-'#cba6f7'}

# 从 ssh / TTY 运行时补上会话环境，好让 hyprctl、makoctl 能重载
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -1)

if [ -f "$src" ]; then
  exec matugen image "$src" -m dark --source-color-index 0
else
  exec matugen color hex "$src" -m dark
fi
