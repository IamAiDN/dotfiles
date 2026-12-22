#
# ~/.bashrc
#

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.cargo/bin:$PATH"
export EDITOR=micro

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
parse_git_branch() {
    git branch --show-current 2>/dev/null | sed 's/^/   /'
}
PS1='\n\[\e[38;2;157;124;216m\]❯\[\e[0m\] \[\e[38;2;232;227;242m\]\W\[\e[0m\]\[\e[38;2;139;132;163m\]$(parse_git_branch)\[\e[0m\] '

dotsync() {
    local msg="${*:-Update dotfiles}"
    git -C "$HOME/dotfiles" add -A && \
    git -C "$HOME/dotfiles" commit -m "$msg" && \
    git -C "$HOME/dotfiles" push
}
