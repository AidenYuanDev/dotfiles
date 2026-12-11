# Dotfiles

## Features

- alacritty
- nvim
- hyprland (Lua config)
- waybar (system info, Wi-Fi / Bluetooth menus)
- swaync (notifications + control center)
- hyprlock / hypridle / hyprpaper
- rofi

![preview](image/preview.png)

## 配色

所有程序的配色由 `~/.config/scripts/theme.sh` 用 matugen 模板（`.config/matugen/templates`）统一生成，生成的文件不进仓库。
`.config/matugen/current` 记录上次用的主题。恢复到新机器后先运行一次：

```sh
~/.config/scripts/theme.sh
```

平时用 `Ctrl + Alt + T`（或 nvim 里的 `<leader>tc`）换主题。
