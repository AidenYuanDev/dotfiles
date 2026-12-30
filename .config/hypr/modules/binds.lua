-- 尽量沿用原 sxhkd 键位
local mod      = "SUPER"
local terminal = "kitty"
local sh       = function(cmd) return hl.dsp.exec_cmd(cmd) end

-- 程序
hl.bind(mod .. " + Return",        sh(terminal), { desc = "终端" })
hl.bind(mod .. " + space",         sh("rofi -show drun"), { desc = "应用启动器" })
hl.bind("CTRL + ALT + space",      sh("~/.config/rofi/launchers/type-7/launcher.sh"), { desc = "应用启动器（大图标）" })
hl.bind(mod .. " + SHIFT + B",     sh("firefox"), { desc = "Firefox" })
hl.bind(mod .. " + ALT + B",       sh("rofi-bluetooth -theme ~/.config/rofi/launchers/type-7/style-5.rasi -location 0"), { desc = "蓝牙设备" })
hl.bind(mod .. " + V",             sh("cliphist list | rofi -dmenu -p 剪贴板 | cliphist decode | wl-copy"), { desc = "剪贴板历史" })

-- 锁屏 / 重载（顺带同步 dotfiles）/ 退出
hl.bind(mod .. " + SHIFT + X",      sh("loginctl lock-session"), { desc = "锁屏" })
hl.bind(mod .. " + SHIFT + Escape", sh("hyprctl reload; sh ~/Project/dotfiles/sync.sh"), { desc = "重载配置并同步 dotfiles" })
hl.bind(mod .. " + ALT + R",        hl.dsp.reload_config(), { desc = "重载配置" })
hl.bind(mod .. " + ALT + Q",        hl.dsp.exit(), { desc = "退出 Hyprland" })

-- 关闭 / 强杀
hl.bind(mod .. " + W",          hl.dsp.window.close(), { desc = "关闭窗口" })
hl.bind(mod .. " + SHIFT + W",  hl.dsp.window.kill(), { desc = "强制结束窗口" })

-- 窗口状态（同 bspwm：t 平铺 / shift+t 伪平铺 / s 浮动 / f 全屏）
hl.bind(mod .. " + T",          hl.dsp.window.float({ action = "unset" }), { desc = "平铺" })
hl.bind(mod .. " + SHIFT + T",  hl.dsp.window.pseudo(), { desc = "伪平铺" })
hl.bind(mod .. " + S",          hl.dsp.window.float({ action = "toggle" }), { desc = "浮动 / 平铺切换" })
hl.bind(mod .. " + F",          hl.dsp.window.fullscreen(), { desc = "全屏" })
hl.bind("CTRL + ALT + M",       hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }), { desc = "最大化（保留状态栏）" })  -- ≈ monocle
hl.bind(mod .. " + CTRL + Y",   hl.dsp.window.pin(), { desc = "置顶（所有工作区可见）" })
hl.bind(mod .. " + E",          hl.dsp.layout("togglesplit"), { desc = "切换分割方向" })

-- 焦点 / 交换（hjkl）
local dirs = { H = "left", J = "down", K = "up", L = "right" }
local pre  = { H = "l",    J = "d",    K = "u",  L = "r" }
for _, key in ipairs({ "H", "J", "K", "L" }) do
    local dir = dirs[key]
    local first = key == "H"   -- 每组只给第一个写说明，快捷键列表里合成一行
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ direction = dir }),
        first and { desc = "[Super + H/J/K/L] 聚焦左/下/上/右的窗口" } or nil)
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.swap({ direction = dir }),
        first and { desc = "[Super + Shift + H/J/K/L] 和左/下/上/右的窗口交换" } or nil)
    hl.bind(mod .. " + CTRL + " .. key,  hl.dsp.layout("preselect " .. pre[key]),
        first and { desc = "[Super + Ctrl + H/J/K/L] 预选下一个窗口出现的方向" } or nil)
end

-- 调整大小（super+alt+hjkl）
hl.bind(mod .. " + ALT + H", hl.dsp.window.resize({ x = -20, y = 0,   relative = true }), { repeating = true, desc = "[Super + Alt + H/J/K/L] 调整窗口大小" })
hl.bind(mod .. " + ALT + L", hl.dsp.window.resize({ x = 20,  y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + K", hl.dsp.window.resize({ x = 0,   y = -20, relative = true }), { repeating = true })
hl.bind(mod .. " + ALT + J", hl.dsp.window.resize({ x = 0,   y = 20,  relative = true }), { repeating = true })

-- 移动浮动窗口（方向键）
hl.bind(mod .. " + left",  hl.dsp.window.move({ x = -20, y = 0,   relative = true }), { repeating = true, desc = "[Super + 方向键] 移动浮动窗口" })
hl.bind(mod .. " + right", hl.dsp.window.move({ x = 20,  y = 0,   relative = true }), { repeating = true })
hl.bind(mod .. " + up",    hl.dsp.window.move({ x = 0,   y = -20, relative = true }), { repeating = true })
hl.bind(mod .. " + down",  hl.dsp.window.move({ x = 0,   y = 20,  relative = true }), { repeating = true })

-- 窗口轮换 / 上一个窗口 / 上一个工作区
hl.bind(mod .. " + C",          hl.dsp.window.cycle_next(), { desc = "下一个窗口" })
hl.bind(mod .. " + SHIFT + C",  hl.dsp.window.cycle_next({ next = false }), { desc = "上一个窗口" })
hl.bind(mod .. " + grave",      hl.dsp.focus({ last = true }), { desc = "回到上一个窗口" })
hl.bind(mod .. " + Tab",        hl.dsp.focus({ workspace = "previous" }), { desc = "回到上一个工作区" })
hl.bind(mod .. " + bracketleft",  hl.dsp.focus({ workspace = "e-1" }), { desc = "左边的工作区" })
hl.bind(mod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }), { desc = "右边的工作区" })
hl.bind(mod .. " + mouse_down",   hl.dsp.focus({ workspace = "e+1" }), { desc = "[Super + 滚轮] 切换工作区" })
hl.bind(mod .. " + mouse_up",     hl.dsp.focus({ workspace = "e-1" }))

-- 工作区 1–10（shift = 发送窗口但不跟过去，同 bspc node -d）
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }),
        i == 1 and { desc = "[Super + 1…0] 切换到工作区 1–10" } or nil)
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }),
        i == 1 and { desc = "[Super + Shift + 1…0] 把窗口送到工作区 1–10（不跟过去）" } or nil)
end

-- 鼠标拖动 / 缩放
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, desc = "[Super + 左键拖动] 移动窗口" })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, desc = "[Super + 右键拖动] 调整窗口大小" })

-- 截图：ctrl+super+c 用 Snipaste 截图（通过 xdg-desktop-portal 抓屏，可标注/贴图/复制），Print 全屏存文件
-- Snipaste 自带的全局快捷键在 Wayland 下无效，所以在这里绑；包装脚本负责把截图从 X11 剪贴板转到 Wayland 剪贴板
hl.bind("CTRL + " .. mod .. " + C", sh("~/.config/scripts/snipaste-snip.sh"), { desc = "截图（Snipaste）" })
hl.bind("CTRL + " .. mod .. " + V", sh("Snipaste paste --clipboard"), { desc = "把剪贴板贴到屏幕上（Snipaste）" })
hl.bind("Print", sh('mkdir -p ~/Pictures/Screenshots && grim ~/Pictures/Screenshots/$(date +%F_%H-%M-%S).png'), { desc = "全屏截图存到 ~/Pictures/Screenshots" })

-- ROG 性能模式：alt+F2 显示当前模式，alt+F3 切到下一个（waybar 上的图标会同步刷新）
hl.bind("ALT + F2", sh("~/.config/scripts/waybar/asus-profile.sh show"), { desc = "显示当前性能模式" })
hl.bind("ALT + F3", sh("~/.config/scripts/waybar/asus-profile.sh next"), { desc = "切换性能模式" })

-- 主题（同 nvim 里的 <leader>tc：NvChad 主题，桌面和终端跟着换）
hl.bind("CTRL + ALT + T",         sh("~/.config/scripts/theme-pick.sh"), { desc = "切换主题" })
hl.bind("CTRL + ALT + SHIFT + T", sh("~/.config/scripts/theme-pick.sh"))  -- 串流客户端（Sunshine 虚拟键盘）发字母时会带上 Shift

-- 快捷键列表（从这里的 desc 生成）
hl.bind(mod .. " + slash", sh("~/.config/scripts/keybinds.sh"), { desc = "快捷键列表" })

-- 控制中心（swaync）：开关面板 / 勿扰
hl.bind(mod .. " + N",         sh("~/.config/scripts/swaync-panel.sh"), { desc = "控制中心" })
hl.bind(mod .. " + SHIFT + N", sh("swaync-client -d -sw"), { desc = "勿扰模式" })

-- 音量 / 亮度 / 媒体
hl.bind("XF86AudioRaiseVolume",  sh("pamixer -i 5"),  { locked = true, repeating = true, desc = "[音量 / 亮度 / 媒体键] 照常使用" })
hl.bind("XF86AudioLowerVolume",  sh("pamixer -d 5"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",         sh("pamixer -t"),    { locked = true })
hl.bind("XF86MonBrightnessUp",   sh("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", sh("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",  sh("playerctl next"),       { locked = true })
hl.bind("XF86AudioPlay",  sh("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", sh("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  sh("playerctl previous"),   { locked = true })
