#!/bin/bash
# 统一配色的唯一入口：
#   theme.sh                     重新套用上次的配色（第一次用时为 catppuccin-macchiato）
#   theme.sh nvchad:palenight    跟着 NvChad 的主题走：nvim 用原版主题，桌面从同一主题取色
#                                （平时直接在 nvim 里 <leader>tc 用 NvChad 的选择器，会自动调用这里）
#   theme.sh tokyonight-storm    用预设（~/.config/matugen/presets/<名字>.json，官方色值）
#   theme.sh '#89b4fa'           从一个主色按 Material You 规则生成
#   theme.sh 壁纸.jpg            从图片取色
m=~/.config/matugen
presets=$m/presets
current=$m/current
src=${1:-$(cat "$current" 2>/dev/null || echo catppuccin-macchiato)}

# 从 ssh / TTY 运行时补上会话环境，好让 hyprctl、makoctl 能重载
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-1}
[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] || export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t "$XDG_RUNTIME_DIR/hypr" 2>/dev/null | head -1)

# 多个 nvim 同时收到 chadrc 变化时只执行一次
exec 9>"$XDG_RUNTIME_DIR/theme.sh.lock"
flock 9
if [ "${THEME_SYNC:-}" = 1 ] && [ "$(cat "$current" 2>/dev/null)" = "$src" ]; then
  exit 0
fi

chadrc=~/.config/nvim/lua/chadrc.lua
set_nvim_theme() { sed -i -E "s/^(\s*theme\s*=\s*)\"[^\"]*\"/\1\"$1\"/" "$chadrc"; }

json=$(mktemp --suffix=.json)
trap 'rm -f "$json" "$json.raw"' EXIT

if [[ "$src" == nvchad:* ]]; then
  name=${src#nvchad:}
  THEME_NAME=$name OUT=$json.raw nvim --headless "+luafile $m/nvchad-extract.lua" +qa >/dev/null 2>&1
  if [ "$(jq -r '.base_30.black // empty' "$json.raw" 2>/dev/null)" = "" ]; then
    echo "找不到 NvChad 主题：$name" >&2; exit 1
  fi
  jq -f "$m/nvchad-to-roles.jq" "$json.raw" > "$json"
  echo "$src" > "$current"   # 先记下，nvim 监视到 chadrc 变化时就不会再触发一次
  # nvim 直接用 NvChad 原版主题：写进 chadrc（开着的 nvim 会监视到并换色）
  set_nvim_theme "$name"
  matugen json "$json"
  exit 0
elif [ -f "$presets/$src.json" ]; then
  # 预设是「角色 → 颜色」对照表，转成 matugen 的 json 格式（深浅模式都用同一组色）
  jq 'del(._comment) | {colors: with_entries(.value = {dark: {color: .value}, default: {color: .value}, light: {color: .value}})}' \
    "$presets/$src.json" > "$json"
  set_nvim_theme matugen   # 先切 chadrc，matugen 的 post_hook 才会按新主题编译 nvim 高亮
  matugen json "$json"
elif [ -f "$src" ]; then
  set_nvim_theme matugen   # 先切 chadrc，matugen 的 post_hook 才会按新主题编译 nvim 高亮
  matugen image "$src" -m dark --source-color-index 0
elif [[ "$src" == \#* ]]; then
  set_nvim_theme matugen   # 先切 chadrc，matugen 的 post_hook 才会按新主题编译 nvim 高亮
  matugen color hex "$src" -m dark
else
  echo "未知预设或参数：$src（可用预设：$(ls "$presets" | sed 's/\.json$//' | xargs)；或 nvchad:<主题名>）" >&2
  exit 1
fi

echo "$src" > "$current"
