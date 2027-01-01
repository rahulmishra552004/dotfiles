# Interactive shells only
[[ $- != *i* ]] && return

# Command history
HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s histappend
shopt -s checkwinsize

# Original prompt
PS1='\[\e[93m\]\u@\h:\[\e[0m\]\w\$ '

case "$TERM" in
    xterm*|rxvt*)
        PS1="\[\e]0;\u@\h: \w\a\]$PS1"
        ;;
esac

# Colours
if command -v dircolors >/dev/null; then
    if [[ -r ~/.dircolors ]]; then
        eval "$(dircolors -b ~/.dircolors)"
    else
        eval "$(dircolors -b)"
    fi
fi

# Original aliases
alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias fgrep='grep -F --color=auto'
alias egrep='grep -E --color=auto'
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

[[ -f ~/.bash_aliases ]] && source ~/.bash_aliases

# Local executables
export PATH="$HOME/.local/bin:$PATH"

# Bash completion
if [[ -r /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
fi

# Optional Rust environment
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# Optional NVM environment
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"
[[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"

# Vim-style command-line editing
set -o vi

# Fuzzy finding
if command -v fzf >/dev/null; then
    eval "$(fzf --bash)"
fi

# Intelligent directory navigation
if command -v zoxide >/dev/null; then
    eval "$(zoxide init bash)"
fi

# Let Yazi's Q change the directory of this shell.
yazi() {
    local arg tmp cwd status
    for arg in "$@"; do
        case "$arg" in
            --cwd-file|--cwd-file=*|--chooser-file|--chooser-file=*)
                command yazi "$@"
                return ;;
        esac
    done
    tmp=$(mktemp) || return 1
    command yazi "$@" --cwd-file="$tmp"
    status=$?
    if (( status == 0 )) && [[ -s $tmp ]]; then
        IFS= read -r -d '' cwd < "$tmp" || :
        builtin cd -- "$cwd" || status=$?
    fi
    rm -f -- "$tmp"
    return "$status"
}
