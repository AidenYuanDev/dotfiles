# ============================================================
# Powerlevel10k Instant Prompt
# ============================================================
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ============================================================
# Pyenv
# ============================================================
eval "$(pyenv init -)"
eval "$(pyenv virtualenv-init -)"

# ============================================================
# Oh-My-Zsh
# ============================================================
export ZSH="$HOME/.oh-my-zsh"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

# ============================================================
# Powerlevel10k
# ============================================================
source ~/.config/powerlevel10k/powerlevel10k.zsh-theme
POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ============================================================
# Aliases
# ============================================================
alias make='make -j$(nproc)'

#Use kitty ssh integration when inside kitty terminal
if [[ "$TERM" == "xterm-kitty" ]]; then
    # kitten ssh needs a POSIX sh on the remote; Windows hosts don't have one
    # 主机名单 plain_ssh_hosts 在 local.zsh 里，不进仓库
    [[ -r ~/.config/zsh/local.zsh ]] && source ~/.config/zsh/local.zsh
    ssh() {
        local a h
        for a in "$@"; do
            for h in $plain_ssh_hosts; do
                [[ "${a#*@}" == ${~h} ]] && { command ssh "$@"; return }
            done
        done
        kitty +kitten ssh "$@"
    }
fi

# ============================================================
# Functions
# ============================================================
cmake() {
  if [[ "$1" == ".." ]]; then
    shift
    command cmake .. -G Ninja -DCMAKE_COLOR_DIAGNOSTICS=ON -DCMAKE_EXPORT_COMPILE_COMMANDS=ON "$@"
  else
    command cmake "$@"
  fi
}

# Created by `pipx` on 2026-07-04 03:07:33
export PATH="$PATH:/home/aiden/.local/bin"

# zstd 压缩默认用满物理核（默认只开 4 线程）
export ZSTD_NBTHREADS=0

# go install 装的工具（GOPATH 已挪到 ~/.local/share/go）
export PATH="$HOME/.local/share/go/bin:$PATH"
