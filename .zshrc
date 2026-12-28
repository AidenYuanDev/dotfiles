# stdin 不是终端时（如 Claude Code），不带路径的 eza 会等 stdin 而卡死，
# 所以只在真实终端里用 eza。必须在 instant prompt 之前判断，它会重定向 stdin
[[ -t 0 && -z $CLAUDECODE ]] && _use_eza=1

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
zstyle ':omz:plugins:eza' 'dirs-first' yes
zstyle ':omz:plugins:eza' 'git-status' yes
zstyle ':omz:plugins:eza' 'icons' yes
plugins=(git ${_use_eza:+eza} zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

# fzf: Ctrl+R 搜历史，Ctrl+T 选文件，Alt+C 跳目录
(( $+commands[fzf] )) && source <(fzf --zsh)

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
[[ -n $_use_eza ]] && alias lt='eza --tree --level=2 --group-directories-first --icons=auto'
unset _use_eza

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
export PATH="$PATH:$HOME/.local/bin"

# zstd 压缩默认用满物理核（默认只开 4 线程）
export ZSTD_NBTHREADS=0

# go install 装的工具（GOPATH 已挪到 ~/.local/share/go）
export PATH="$HOME/.local/share/go/bin:$PATH"
