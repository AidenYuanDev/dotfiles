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

## zsh

`.zshrc` 依赖下面这些，新机器上先装好再复制 `.zshrc`、`.zshenv` 和 `.p10k.zsh`，否则启动会报错：

```sh
sudo pacman -S --needed zsh git eza fzf pyenv
yay -S --needed pyenv-virtualenv   # AUR，用其他 AUR helper 也行

git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.config/powerlevel10k
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions.git ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

chsh -s "$(command -v zsh)"
```

图标需要终端使用 Nerd Font。不走 `kitten ssh` 的主机写在 `~/.config/zsh/local.zsh`（不进仓库，可选）：

```sh
plain_ssh_hosts=(my-windows-host)
```

## 配色

所有程序的配色由 `~/.config/scripts/theme.sh` 用 matugen 模板（`.config/matugen/templates`）统一生成，生成的文件不进仓库。
`.config/matugen/current` 记录上次用的主题。恢复到新机器后先运行一次：

```sh
~/.config/scripts/theme.sh
```

平时用 `Ctrl + Alt + T`（或 nvim 里的 `<leader>tc`）换主题。
