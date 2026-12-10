hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- XWayland 拖拽修正
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

hl.window_rule({
    name  = "float-dialogs",
    match = { class = "^(pavucontrol|org.pulseaudio.pavucontrol|blueman-manager|nm-connection-editor|org.fcitx.fcitx5-config-qt)$" },
    float = true,
})

hl.window_rule({
    -- Snipaste 的贴图窗口
    name  = "snipaste",
    match = { class = "^Snipaste$" },
    float = true,
    pin   = true,
})

hl.window_rule({
    -- 游戏帧数超过刷新率时允许撕裂，换最低延迟（Wine/Proton 游戏的 class 是 xxx.exe 或 steam_app_N）
    name  = "games-tearing",
    match = { class = "^(steam_app_\\d+|.*\\.exe)$" },
    immediate = true,
})

hl.window_rule({
    -- 终端 3% 透明、不模糊（原 picom 是 0.93；nvim 背景透明后 0.93 会把壁纸的暖色混进来、显得发灰）
    name  = "terminal-opacity",
    match = { class = "^(kitty|Alacritty|st-256color)$" },
    opacity = "0.97",
    no_blur = true,
})
