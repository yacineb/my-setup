#!/usr/bin/env bash
# Homebrew on Linux + the SAME CLI tools as macOS (list read from scripts/homebrew.sh)

header "Homebrew (Linux) + CLI tools"

BREW_PREFIX="/home/linuxbrew/.linuxbrew"

if [[ ! -x "$BREW_PREFIX/bin/brew" ]]; then
    info "Installing Homebrew"
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    warn "Homebrew already installed"
fi

eval "$("$BREW_PREFIX/bin/brew" shellenv)"

if ! grep -q 'linuxbrew/bin/brew shellenv' "$BASHRC" 2>/dev/null; then
    append_block "$BASHRC" "homebrew" << 'BLOCK'
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
BLOCK
fi

# Same formulae as macOS — single source of truth
eval "$(sed -n '/^FORMULAE=(/,/^)/p' "$SCRIPT_DIR/scripts/homebrew.sh")"

brew_install_all() {
    local pkg
    for pkg in "$@"; do
        if brew list "${pkg##*/}" &>/dev/null; then
            echo "  - $pkg (already installed)"
        else
            echo "  - $pkg (installing...)"
            brew install "$pkg" || warn "Failed to install $pkg"
        fi
    done
}

info "Installing shared formulae..."
brew_install_all "${FORMULAE[@]}"
