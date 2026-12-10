#!/usr/bin/env python3
# 快捷键列表：读 Hyprland 当前生效的绑定（hyprctl binds -j），只列出 binds.lua 里写了 desc 的，用 rofi 显示（可搜索）
# desc 以 [按键] 开头时，用方括号里的文字代替自动生成的按键名（循环绑定合成一行用）
import json, subprocess, unicodedata, re

MODS = [(64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift")]
KEYS = {
    "Return": "Enter", "space": "Space", "grave": "`", "Escape": "Esc", "Tab": "Tab",
    "bracketleft": "[", "bracketright": "]", "slash": "/", "Print": "PrtSc",
    "left": "←", "right": "→", "up": "↑", "down": "↓",
}

def width(s):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in s)

def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")

binds = json.loads(subprocess.run(["hyprctl", "binds", "-j"], capture_output=True, text=True).stdout)
rows = []
for b in binds:
    desc = b.get("description") or ""
    if not b.get("has_description") or not desc:
        continue
    m = re.match(r"^\[(.+?)\]\s*(.*)$", desc)
    if m:
        keys, desc = m.group(1), m.group(2)
    else:
        mods = [n for bit, n in MODS if b["modmask"] & bit]
        key = KEYS.get(b["key"], b["key"].upper() if len(b["key"]) == 1 else b["key"])
        keys = " + ".join(mods + [key])
    rows.append((keys, desc))

pad = max(width(k) for k, _ in rows) + 4
lines = [f"<b>{esc(k)}</b>{' ' * (pad - width(k))}{esc(d)}" for k, d in rows]

subprocess.run(
    ["rofi", "-dmenu", "-i", "-markup-rows", "-no-custom", "-p", "快捷键",
     "-theme", "~/.config/rofi/launchers/type-7/style-5.rasi", "-location", "0",
     "-theme-str", "window { width: 900px; } listview { lines: 14; }"],
    input="\n".join(lines), text=True)
