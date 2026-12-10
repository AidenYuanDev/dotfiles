#!/bin/bash
# Snipaste 截图（Ctrl+Super+C）。
# Snipaste 跑在 XWayland 上，截完复制的图只进 X11 剪贴板，截图界面一关 Hyprland 就不同步到 Wayland 剪贴板，
# 所以这里盯着它的日志：截图结束时如果目的地是剪贴板，就把 X11 剪贴板里的图转存到 Wayland 剪贴板。
log=~/.snipaste/splog.txt
export DISPLAY=${DISPLAY:-:0}

# 只看这次截图之后写的日志；最多等 5 分钟
timeout 300 tail -n0 -F "$log" 2>/dev/null | {
    to_clipboard=
    while IFS= read -r line; do
        case "$line" in
            *"destination: clipboard"*) to_clipboard=1 ;;
            *"Snipper: quit"*) break ;;
        esac
    done
    if [ -n "$to_clipboard" ]; then
        sleep 0.2
        xclip -selection clipboard -t image/png -o | wl-copy -t image/png
    fi
} &

sleep 0.2
Snipaste snip
wait
