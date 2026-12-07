#!/usr/bin/env bash
# Set up shell integrations in .zshrc


ZSHRC="$HOME/.bashrc"
MARKER="# --- terminal-dev-setup ---"

    cat >> "$ZSHRC" << SHELL

$MARKER
# Starship prompt
eval "\$(starship init bash)"

# Zoxide (smart cd)
eval "\$(zoxide init bash)"

# fzf keybindings
source <(fzf --bash)

# Aliases
alias lg="lazygit"
alias y="yazi"
alias e="hx"
alias cat="bat --plain"
alias ls="ls --color=auto"
alias ll="ls -la"
alias gs="git status"
alias gd="git diff"
alias gl="git log --oneline -20"

# Helix as default editor
export EDITOR="hx"
export VISUAL="hx"

# krew (kubectl plugin manager)
export PATH="\${KREW_ROOT:-\$HOME/.krew}/bin:\$PATH"

# Yazi: cd to directory on exit (Ctrl+Q)
function ya() {
    local tmp="\$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "\$@" --cwd-file="\$tmp"
    if cwd="\$(cat -- "\$tmp")" && [ -n "\$cwd" ] && [ "\$cwd" != "\$PWD" ]; then
        cd -- "\$cwd"
    fi
    rm -f -- "\$tmp"
}
$MARKER
SHELL

