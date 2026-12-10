hl.on("hyprland.start", function()
    -- 把会话环境交给 systemd/dbus 用户服务（Sunshine、portal 依赖它）
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE DISPLAY XMODIFIERS QT_IM_MODULE")

    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("Snipaste")
    hl.exec_cmd("asusctl leds set off")

    -- Sunshine 要等环境导入之后再（重）启
    hl.exec_cmd("sleep 2; systemctl --user restart app-dev.lizardbyte.app.Sunshine.service")

    -- 开机自动登录后先锁屏（同原 bspwmrc）
    hl.exec_cmd("hyprlock")
end)
