#!/bin/bash
# 全局主题选择器：效果同 nvim 里的 <leader>tc（NvChad 主题选择器）
# rofi 菜单（样式同应用启动器 type-7/style-5）；↑↓ 移动即预览（整个桌面、终端、nvim 一起换），
# 回车确定，Esc 恢复原来的主题。亮色和暗色主题分成两页（rofi 的两个模式），Tab 切换，打开时停在当前主题那一页。主题列表和 NvChad 一致（base46 自带 + ~/.config/nvim/lua/themes），切换交给 theme.sh。
#
# 实现：rofi 的 script 模式。↑↓ 改绑成自定义按键（kb-custom-1/2），每按一次 rofi 调用本脚本，
# 脚本算出下一个主题、在后台预览，再用 keep-selection + new-selection 让 rofi 把光标移过去。
# 用法：theme-pick.sh            打开选择器（快捷键调用这个）
#       theme-pick.sh --mode dark|light   （内部用）rofi 的 script 模式
#       theme-pick.sh --preview 名字   （内部用）延迟预览
self=$(realpath "$0")
theme_sh=~/.config/scripts/theme.sh
chadrc=~/.config/nvim/lua/chadrc.lua
run=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
state=$run/theme-pick.state     # 最新想预览的主题
chosen=$run/theme-pick.chosen   # 回车选中的主题
orig=$run/theme-pick.orig       # 打开时的主题（显示用）
lock=$run/theme-pick.lock

chadrc_theme() { sed -nE 's/^\s*theme\s*=\s*"([^"]+)".*/\1/p' "$chadrc" | head -1; }
list_themes() {   # $1 = dark / light（主题文件里的 M.type）
  # matugen 是 theme.sh 的预设配色模式，颜色来自上次生成的结果，预览时会被覆盖，所以不列出
  grep -lE "type\s*=\s*\"$1\"" ~/.local/share/nvim/lazy/base46/lua/base46/themes/*.lua ~/.config/nvim/lua/themes/*.lua 2>/dev/null |
    xargs -n1 basename | sed 's/\.lua$//' | grep -vx matugen | sort -u
}
preview() {
  echo "$1" > "$state"
  setsid "$self" --preview "$1" </dev/null >/dev/null 2>&1 &
}

case $1 in
--preview)
  # 光标快速划过时只预览停下来的那个
  sleep 0.15
  flock "$lock" bash -c '[ "$(cat "$1")" = "$2" ] && "$3" "nvchad:$2"' _ "$state" "$2" "$theme_sh" >/dev/null 2>&1
  exit 0
  ;;

--mode)
  kind=$2; shift   # rofi 会把选中的条目追加在参数后面，shift 之后仍是 $2
  mapfile -t themes < <(list_themes "$kind")
  emit() {   # 输出整个列表，光标放在第 $1 个（从 0 数）
    printf '\0message\x1f当前：%s　↑↓ 预览 · Tab 亮/暗 · 回车确定\n' "$(cat "$orig")"
    printf '\0use-hot-keys\x1ftrue\n\0no-custom\x1ftrue\n\0keep-selection\x1ftrue\n\0keep-filter\x1ftrue\n'
    printf '\0new-selection\x1f%s\n' "$1"
    printf '%s\n' "${themes[@]}"
  }
  index_of() { for i in "${!themes[@]}"; do [ "${themes[$i]}" = "$1" ] && { echo "$i"; return; }; done; echo 0; }
  # 和 rofi 默认的匹配规则一样：输入按空格分词，每个词都要（不分大小写）出现在名字里
  matches() {
    local name=${1,,} w
    for w in ${ROFI_INPUT,,}; do [[ $name == *"$w"* ]] || return 1; done
  }

  case ${ROFI_RETV:-0} in
  0) emit "$(index_of "$(cat "$orig")")" ;;
  1) echo "$2" > "$chosen" ;;   # 回车：记下选择，不输出任何东西 rofi 就会关闭
  10|11)
    # 10 = ↓，11 = ↑：在当前过滤结果里找下一个（循环）
    cur=$(index_of "$2"); n=${#themes[@]}
    [ "$ROFI_RETV" = 10 ] && step=1 || step=$((n - 1))
    next=$cur
    for ((k = 0; k < n; k++)); do
      next=$(((next + step) % n))
      matches "${themes[$next]}" && break
    done
    preview "${themes[$next]}"
    emit "$next"
    ;;
  esac
  exit 0
  ;;
esac

# ---- 打开选择器 ----
pgrep -x rofi >/dev/null && exit 0
orig_theme=$(chadrc_theme)
orig_src=$(cat ~/.config/matugen/current 2>/dev/null)
echo "$orig_theme" > "$orig"
: > "$chosen"
: > "$state"

# 打开当前主题所在的那一页
start=暗色; kind=dark
list_themes light | grep -qxF "$orig_theme" && { start=亮色; kind=light; }
row=$(list_themes "$kind" | grep -nxF "$orig_theme" | cut -d: -f1)
rofi -show "$start" -modi "暗色:$self --mode dark,亮色:$self --mode light" -selected-row "$(( ${row:-1} - 1 ))" \
  -theme ~/.config/rofi/launchers/type-7/style-5.rasi \
  -theme-str 'entry { placeholder: "搜索主题"; } button { width: 64px; padding: 8px; horizontal-align: 0.5; } button selected { background-color: @primary; text-color: @background; }' \
  -kb-element-next "" -kb-element-prev "" \
  -kb-mode-next Tab,Shift+Right,Control+Tab -kb-mode-previous ISO_Left_Tab,Shift+Left,Control+ISO_Left_Tab \
  -kb-row-down Control+n -kb-row-up Control+p \
  -kb-custom-1 Down -kb-custom-2 Up

name=$(cat "$chosen")
: > "$state"   # 之后不再预览
if [ -n "$name" ]; then
  out=$(flock "$lock" "$theme_sh" "nvchad:$name" 2>&1) || notify-send "主题切换失败" "$out"
else
  # Esc：等正在进行的预览结束，再恢复打开前的配色
  flock "$lock" true
  if [ "$(cat ~/.config/matugen/current 2>/dev/null)" != "$orig_src" ] && [ -n "$orig_src" ]; then
    "$theme_sh" "$orig_src" >/dev/null 2>&1
  fi
  if [ "$(chadrc_theme)" != "$orig_theme" ]; then
    sed -i -E "s/^(\s*theme\s*=\s*)\"[^\"]*\"/\1\"$orig_theme\"/" "$chadrc"
    ~/.config/matugen/reload-nvim.sh
  fi
fi
