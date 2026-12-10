hl.config({
    dwindle = {
        preserve_split     = true,
        default_split_ratio = 1.04,  -- ≈ bspwm split_ratio 0.52（这里的取值范围是 0.1–1.9，1.0 为对半）
    },
    master = { new_status = "master" },
})

-- 单窗口 / 最大化时无边框（≈ borderless_monocle）
hl.window_rule({
    name  = "no-border-maximized",
    match = { fullscreen = true },
    border_size = 0,
    rounding    = 0,
})
