#!/bin/bash
# 统一配色的唯一入口：
#   theme.sh                     默认预设（catppuccin-macchiato）
#   theme.sh tokyonight-storm    用预设（~/.config/matugen/presets/<名字>.json，手工配色原样套用）
#   theme.sh '#89b4fa'           从一个主色按 Material You 规则生成
#   theme.sh 壁纸.jpg            从图片取色
src=${1:-catppuccin-macchiato}
presets=~/.config/matugen/presets

# 从 ssh / TTY 运行时补上会话环境，好让 hyprctl、makoctl 能重载
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -1)

if [ -f "$presets/$src.json" ]; then
  # 预设是「角色 → 颜色」对照表，转成 matugen 的 json 格式（深浅模式都用同一组色）
  json=$(mktemp --suffix=.json)
  trap 'rm -f "$json"' EXIT
  jq 'del(._comment) | {colors: with_entries(.value = {dark: {color: .value}, default: {color: .value}, light: {color: .value}})}' \
    "$presets/$src.json" > "$json"
  matugen json "$json"

elif [ -f "$src" ]; then
  matugen image "$src" -m dark --source-color-index 0
elif [[ "$src" == \#* ]]; then
  matugen color hex "$src" -m dark
else
  echo "未知预设或参数：$src（可用预设：$(ls "$presets" | sed 's/\.json$//' | xargs)）" >&2
  exit 1
fi
