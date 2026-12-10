-- 只用 NVIDIA 独显（/dev/dri/nvidia-dgpu 由 /etc/udev/rules.d/61-nvidia-dgpu-symlink.rules 生成）
hl.env("AQ_DRM_DEVICES", "/dev/dri/nvidia-dgpu")
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")

-- 光标
hl.env("XCURSOR_THEME", "Bibata-Modern-TokyoNight")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- GTK 主题：显式指定，覆盖 X 时代残留在 systemd 用户环境里的 GTK_THEME=Tokyonight-Dark-BL
-- （Linger=yes，用户管理器不随会话重启；旧值会让 matugen 的 gtk.css 配色失效）
hl.env("GTK_THEME", "adw-gtk3-dark")
-- 同理：会话里残留 QT_QPA_PLATFORMTHEME=qt5ct（未安装），改回与 /etc/environment 一致的 gtk3
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

-- 工具包走 Wayland
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland,x11")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- 输入法：Wayland 下 GTK 走 text-input，不设 GTK_IM_MODULE
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("INPUT_METHOD", "fcitx")
hl.env("GLFW_IM_MODULE", "ibus")

-- Firefox NVIDIA 硬解（原 .xprofile）
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")

-- Steam 客户端界面跟随 1.25 缩放
hl.env("STEAM_FORCE_DESKTOPUI_SCALING", "1.25")
