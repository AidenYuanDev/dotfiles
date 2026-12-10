-- 颜色来自 matugen 生成的 colors.lua（入口：~/.config/scripts/theme.sh）
local c = require("modules.colors")

hl.config({
    general = {
        gaps_in     = 6,   -- 相邻窗口间距 12，同 bspwm window_gap
        gaps_out    = 12,
        border_size = 2,
        col = {
            active_border   = { colors = { c.primary, c.tertiary }, angle = 45 },
            inactive_border = c.outline_variant,
        },
        resize_on_border = true,
        allow_tearing    = true,   -- 只对 rules.lua 里标了 immediate 的窗口（游戏）生效
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 16,  -- 同 picom corner-radius
        rounding_power = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 16, render_power = 3, color = c.shadow },
        blur   = { enabled = true, size = 5, passes = 2, vibrancy = 0.1696 },
    },

    animations = { enabled = true },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        disable_scale_notification = true,
        vrr = 1,  -- 全局可变刷新率（若桌面上出现闪烁/鼠标卡顿，改成 2 = 仅全屏）  -- Sunshine 各种分辨率下 1.25 不整除时会自动换邻近值
    },

    layers = { allow_new_top_layers_over_existing_fullscreen = true },

    xwayland = { force_zero_scaling = true },
})

hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},   {0.32, 1} } })
hl.curve("linear",       { type = "bezier", points = { {0, 0},      {1, 1} } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5},  {0.75, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0},   {0.1, 1} } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",   style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
