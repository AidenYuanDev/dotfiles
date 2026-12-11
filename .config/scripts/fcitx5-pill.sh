#!/bin/bash
# 按输入法的字体，生成胶囊形（同心圆角）的候选框和高亮块，然后重启 fcitx5。
# 改了字体之后运行一次即可。注意：候选框字体在 ~/.config/fcitx5/conf/classicui.conf 的 Font=（默认 "Sans 10"），
# 主题 theme.conf 里的 Font 不起作用。
#
# 原理（照 fcitx5 classicui 的源码 inputwindow.cpp）：
#   候选字高度 = 字体 ascent + descent（按 96 DPI；主题开了 ScaleWithDPI，图片和字按同样比例缩放，所以任何缩放比例都适用）
#   高亮块高度 = 候选字高度 + Highlight/Margin 上下；svg 高度和它完全一致，九宫格就不会拉伸，两头是正半圆
#   候选框高度 = 高亮块高度 + ContentMargin 上下；外框半径 = 高亮半径 + 内边距（同心圆角）
set -e
pad_y=11    # 候选字上下留白
gap=10      # 高亮块到候选框边缘的距离（ContentMargin）

theme_name=$(sed -n 's/^Theme=//p' ~/.config/fcitx5/conf/classicui.conf)
dir=~/.local/share/fcitx5/themes/$theme_name
conf=$dir/theme.conf
[ -f "$conf" ] || { echo "找不到主题：$conf" >&2; exit 1; }
font=$(sed -n 's/^Font=//p' ~/.config/fcitx5/conf/classicui.conf | tr -d '"')
font=${font:-Sans 10}   # fcitx5 的默认值

h=$(python3 -I - "$font" <<'EOF'
import sys, gi
gi.require_version('Pango', '1.0'); gi.require_version('PangoCairo', '1.0')
from gi.repository import Pango, PangoCairo
ctx = PangoCairo.FontMap.get_default().create_context()
PangoCairo.context_set_resolution(ctx, 96)
m = ctx.get_metrics(Pango.FontDescription.from_string(sys.argv[1]), None)
print(round((m.get_ascent() + m.get_descent()) / Pango.SCALE))   # 同 PANGO_PIXELS
EOF
)

H=$((h + 2 * pad_y))          # 高亮块高度
R=$(( (H + 1) / 2 ))          # 左右边距要放得下整个半圆
P=$((H + 2 * gap))            # 候选框高度（单行）
PR=$(( (P + 1) / 2 ))
hl_color=$(awk '/^\[InputPanel\/Highlight\]/{s=1;next} /^\[/{s=0} s&&/^Color=/{sub(/^Color=/,"");print;exit}' "$conf")
bg_color=$(awk '/^\[InputPanel\/Background\]/{s=1;next} /^\[/{s=0} s&&/^Color=/{sub(/^Color=/,"");print;exit}' "$conf")

cat > "$dir/highlight.svg" <<EOF
<svg width="$((2 * R + 2))" height="$H" version="1.1" xmlns="http://www.w3.org/2000/svg">
  <rect width="$((2 * R + 2))" height="$H" rx="$(awk "BEGIN{print $H/2}")" fill="$hl_color"/>
</svg>
EOF
cat > "$dir/panel.svg" <<EOF
<svg width="$((2 * PR + 2))" height="$P" version="1.1" xmlns="http://www.w3.org/2000/svg">
  <rect width="$((2 * PR + 2))" height="$P" rx="$(awk "BEGIN{print $P/2}")" fill="$bg_color"/>
</svg>
EOF

# 改 theme.conf 里某一节的 Left/Right/Top/Bottom（没有这一节就加在文件末尾）
set_margin() {   # 节名 左 右 上 下
  python3 -I - "$conf" "$@" <<'EOF'
import re, sys
conf, name, l, r, t, b = sys.argv[1:]
s = open(conf).read()
body = f"Left={l}\nRight={r}\nTop={t}\nBottom={b}\n"
pat = re.compile(r'(\[%s\]\n)((?:#.*\n)*)(?:(?:Left|Right|Top|Bottom)=.*\n?)*' % re.escape(name))
if pat.search(s):
    s = pat.sub(lambda m: m.group(1) + m.group(2) + body, s, count=1)
else:
    s = s.rstrip("\n") + f"\n\n[{name}]\n" + body
open(conf, "w").write(s)
EOF
}
set_margin InputPanel/TextMargin        "$R" "$R" "$pad_y" "$pad_y"
set_margin InputPanel/Highlight/Margin  "$R" "$R" "$pad_y" "$pad_y"
set_margin InputPanel/ContentMargin     "$gap" "$gap" "$gap" "$gap"
set_margin InputPanel/Background/Margin "$PR" "$PR" "$(((P - 1) / 2))" "$(((P - 1) / 2))"   # 九宫格中间至少留 1 行
sed -i 's/^# *Image=panel.svg/Image=panel.svg/; s/^# *Image=highlight.svg/Image=highlight.svg/' "$conf"

echo "字体 $font：字高 $h，高亮块 ${H}px（半径 $(awk "BEGIN{print $H/2}")），候选框 ${P}px（半径 $(awk "BEGIN{print $P/2}")）"
# 重启 fcitx5 让主题生效（fcitx5-remote -r 不会重新读图片）；经 Hyprland 启动，环境变量和自启时一样
if pgrep -x fcitx5 >/dev/null; then
  hyprctl dispatch 'hl.dsp.exec_cmd("fcitx5 -d --replace")' >/dev/null 2>&1 || { setsid fcitx5 -d --replace >/dev/null 2>&1 & }
fi
