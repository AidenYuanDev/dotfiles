-- 常驻程序（waybar、hyprpaper、hypridle、hyprpolkitagent、mako、Sunshine）都由 systemd 用户服务管理：
-- 挂了会自动重启，日志用 journalctl --user -u <服务名> 查看。
-- 这里先把会话环境导入 systemd，再拉起 hyprland-session.target → graphical-session.target。
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE DISPLAY XMODIFIERS QT_IM_MODULE GTK_THEME"
        .. " && systemctl --user start hyprland-session.target")

    -- XWayland 程序按 1.25 倍渲染（force_zero_scaling 下由程序自己缩放）
    hl.exec_cmd("echo 'Xft.dpi: 120' | xrdb -merge")

    -- 不需要常驻管理的小程序
    hl.exec_cmd("fcitx5 -d --replace")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("Snipaste")
    hl.exec_cmd("asusctl leds set off")

    -- 开机自动登录后先锁屏
    hl.exec_cmd("hyprlock")
end)

hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user stop hyprland-session.target")
end)
