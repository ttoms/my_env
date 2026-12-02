# ============================================================
#  bashrc — 通用开发环境配置
# ============================================================

# ---- 编辑器 / 语言 ----
export EDITOR=vim
export VISUAL=vim
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# 禁用终端流控（让 vim 的 Ctrl+S/Ctrl+Q 生效，而非挂起输出）
stty -ixon 2>/dev/null

# macOS 终端真彩色：vim 的 termguicolors 依赖 $COLORTERM=truecolor
# 注意：macOS 自带 Terminal.app 不支持 truecolor，强开会让 onedark 底色异常（全蓝），故排除
if [ "$(uname -s)" = "Darwin" ] && [ -z "$COLORTERM" ]; then
    case "$TERM_PROGRAM" in
        Apple_Terminal) ;;   # Terminal.app 不支持，保持 256 色
        *) export COLORTERM=truecolor ;;
    esac
fi

# ---- 历史记录 ----
export HISTSIZE=100000
export HISTFILESIZE=200000
export HISTCONTROL=ignoreboth:erasedups
export HISTTIMEFORMAT="%F %T  "
shopt -s histappend          # 追加而非覆盖
shopt -s cmdhist             # 多行命令存为一条
shopt -s checkwinsize        # 换行自适应

# ---- 常用别名 ----
# ls 颜色（GNU 用 --color=auto，BSD/macOS 用 -G）
if [ "$(uname -s)" != "Darwin" ] && ls --color=auto -d . >/dev/null 2>&1; then
    alias ls='ls --color=auto'
    alias ll='ls -alF --color=auto'
    alias la='ls -A --color=auto'
    alias l='ls -CF --color=auto'
else
    alias ls='ls -G'
    alias ll='ls -alFG'
    alias la='ls -AG'
    alias l='ls -CFG'
fi
alias h='history'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias mkdir='mkdir -pv'

# 防止误操作（删除/覆盖需确认）
alias rm='rm -i'
alias mv='mv -i'

# grep 高亮
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

# git
alias gs='git status -sb'
alias gl='git log --oneline --graph --decorate -20'
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gp='git push'
alias gpl='git pull'
alias gco='git checkout'
alias gb='git branch'

# 磁盘 / 大小（人类可读）
alias df='df -h'
alias du='du -h'

# vim 相关
alias v='vim'
alias vi='vim'
# GUI vim：Linux 用 gvim/gvimdiff，Mac 用 mvim/mvimdiff（MacVim）
case "$(uname -s)" in
    Darwin)
        alias g='mvim'
        alias gd='mvimdiff'
        ;;
    *)
        alias g='gvim'
        alias gd='gvimdiff'
        ;;
esac
alias vc='vim ~/.bashrc'       # 编辑 bashrc
alias sc='source ~/.bashrc'    # 重新加载 bashrc
alias vrc='vim ~/.vimrc'       # 编辑 vimrc

# cd 后自动 ls
cd() {
    builtin cd "$@" && ls
}

# ---- 提示符（git 感知）----
parse_git_branch() {
    git branch 2>/dev/null | sed -e '/^[^*]/d' -e 's/\* \(.*\)/ (\1)/'
}
export PS1='\[\033[32m\][\u@\h \[\033[38;5;81m\]\w\[\033[32m\]]\[\033[92m\]$(parse_git_branch)\[\033[00m\]\n\[\033[32m\]>\[\033[00m\] '

# ---- PATH ----
export PATH="$HOME/bin:$HOME/.local/bin:$PATH"

# ---- 补全 ----
if [ -f /etc/bash_completion ] && ! shopt -oq posix; then
    . /etc/bash_completion
fi

# ---- 重负载限内存运行 ----
# 小内存机器（如 1.6G ECS）跑编译前必须限内存，否则整机 swap 抖动会假死。
# 用法：hb make -j1 / hb verilator --cc ...
hb() {
    if command -v systemd-run >/dev/null 2>&1; then
        systemd-run --scope --quiet -p MemoryMax=400M -p MemorySwapMax=200M nice -n 19 "$@"
    else
        nice -n 19 "$@"   # macOS 无 systemd
    fi
}

# ---- 本机专属配置 ----
# 放本机路径别名、API key 等私密/专属内容
if [ -f ~/.bashrc_local ]; then
    . ~/.bashrc_local
fi
