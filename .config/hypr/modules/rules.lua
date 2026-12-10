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
