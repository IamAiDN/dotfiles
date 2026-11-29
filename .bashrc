#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
parse_git_branch() {
    git branch --show-current 2>/dev/null | sed 's/^/   /'
}
PS1='\n\[\e[1;36m\]❯\[\e[0m\] \[\e[1;34m\]\W\[\e[0m\]\[\e[1;32m\]$(parse_git_branch)\[\e[0m\] '

dotsync() {
    local msg="${*:-Update dotfiles}"
    git -C "$HOME/dotfiles" add -A && \
    git -C "$HOME/dotfiles" commit -m "$msg" && \
    git -C "$HOME/dotfiles" push
}
