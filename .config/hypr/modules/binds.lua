-- 尽量沿用原 sxhkd 键位
local mod      = "SUPER"
local terminal = "kitty"
local sh       = function(cmd) return hl.dsp.exec_cmd(cmd) end

-- 程序
hl.bind(mod .. " + Return",        sh(terminal))
hl.bind(mod .. " + space",         sh("rofi -show drun"))
hl.bind("CTRL + ALT + space",      sh("~/.config/rofi/launchers/type-7/launcher.sh"))
hl.bind(mod .. " + SHIFT + B",     sh("firefox"))
hl.bind(mod .. " + ALT + B",       sh("rofi-bluetooth -theme ~/.config/rofi/launchers/type-7/style-5.rasi -location 0"))
hl.bind(mod .. " + V",             sh("cliphist list | rofi -dmenu -p 剪贴板 | cliphist decode | wl-copy"))

-- 锁屏 / 重载（顺带同步 dotfiles）/ 退出
hl.bind(mod .. " + SHIFT + X",      sh("loginctl lock-session"))
hl.bind(mod .. " + SHIFT + Escape", sh("hyprctl reload; sh ~/Project/dotfiles/sync.sh"))
hl.bind(mod .. " + ALT + R",        hl.dsp.reload_config())
hl.bind(mod .. " + ALT + Q",        hl.dsp.exit())

-- 关闭 / 强杀
hl.bind(mod .. " + W",          hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + W",  hl.dsp.window.kill())

-- 窗口状态（同 bspwm：t 平铺 / shift+t 伪平铺 / s 浮动 / f 全屏）
hl.bind(mod .. " + T",          hl.dsp.window.float({ action = "unset" }))
hl.bind(mod .. " + SHIFT + T",  hl.dsp.window.pseudo())
hl.bind(mod .. " + S",          hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + F",          hl.dsp.window.fullscreen())
hl.bind("CTRL + ALT + M",       hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))  -- ≈ monocle
hl.bind(mod .. " + CTRL + Y",   hl.dsp.window.pin())
hl.bind(mod .. " + E",          hl.dsp.layout("togglesplit"))

-- 焦点 / 交换（hjkl）
local dirs = { H = "left", J = "down", K = "up", L = "right" }
local pre  = { H = "l",    J = "d",    K = "u",  L = "r" }
for key, dir in pairs(dirs) do
    hl.bind(mod .. " + " .. key,              hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key,      hl.dsp.window.swap({ direction = dir }))
    hl.bind(mod .. " + CTRL + " .. key,       hl.dsp.layout("preselect " .. pre[key]))
end

-- 调整大小（super+alt+hjkl）
hl.bind(mod .. " + ALT + H", hl.dsp.window.resize({ x = -20, y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + L", hl.dsp.window.resize({ x = 20,  y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + K", hl.dsp.window.resize({ x = 0,   y = -20, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + J", hl.dsp.window.resize({ x = 0,   y = 20,  relative = true }), { repeating = true })

-- 移动浮动窗口（方向键）
hl.bind(mod .. " + left",  hl.dsp.window.move({ x = -20, y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + right", hl.dsp.window.move({ x = 20,  y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + up",    hl.dsp.window.move({ x = 0,   y = -20, relative = true }), { repeating = true })
hl.bind(mod .. " + down",  hl.dsp.window.move({ x = 0,   y = 20,  relative = true }), { repeating = true })

-- 窗口轮换 / 上一个窗口 / 上一个工作区
hl.bind(mod .. " + C",          hl.dsp.window.cycle_next())
hl.bind(mod .. " + SHIFT + C",  hl.dsp.window.cycle_next({ next = false }))
hl.bind(mod .. " + grave",      hl.dsp.focus({ last = true }))
hl.bind(mod .. " + Tab",        hl.dsp.focus({ workspace = "previous" }))
hl.bind(mod .. " + bracketleft",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

-- 工作区 1–10（shift = 发送窗口但不跟过去，同 bspc node -d）
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- 鼠标拖动 / 缩放
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- 截图：ctrl+super+c 用 Snipaste 截图（通过 xdg-desktop-portal 抓屏，可标注/贴图/复制），Print 全屏存文件
-- Snipaste 自带的全局快捷键在 Wayland 下无效，所以在这里绑；包装脚本负责把截图从 X11 剪贴板转到 Wayland 剪贴板
hl.bind("CTRL + " .. mod .. " + C", sh("~/.config/scripts/snipaste-snip.sh"))
hl.bind("CTRL + " .. mod .. " + V", sh("Snipaste paste --clipboard"))
hl.bind("Print", sh('mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png'))

-- ROG 性能模式：alt+F2 显示当前模式，alt+F3 切到下一个（waybar 上的图标会同步刷新）
hl.bind("ALT + F2", sh("~/.config/scripts/waybar/asus-profile.sh show"))
hl.bind("ALT + F3", sh("~/.config/scripts/waybar/asus-profile.sh next"))

-- 控制中心（swaync）：开关面板 / 勿扰
hl.bind(mod .. " + N",         sh("swaync-client -t -sw"))
hl.bind(mod .. " + SHIFT + N", sh("swaync-client -d -sw"))

-- 音量 / 亮度 / 媒体
hl.bind("XF86AudioRaiseVolume",  sh("pamixer -i 5"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  sh("pamixer -d 5"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",         sh("pamixer -t"),    { locked = true })
hl.bind("XF86MonBrightnessUp",   sh("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", sh("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",  sh("playerctl next"),       { locked = true })
hl.bind("XF86AudioPlay",  sh("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", sh("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  sh("playerctl previous"),   { locked = true })
