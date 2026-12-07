#!/usr/bin/env bash
# nvm + latest Node LTS

header "nvm / Node.js"

export NVM_DIR="$HOME/.nvm"

if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    warn "nvm already installed"
else
    NVM_VERSION="$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest \
        | grep -Po '"tag_name":\s*"\K[^"]+' || echo v0.40.3)"
    info "Installing nvm $NVM_VERSION"
    # The installer adds the loader lines to ~/.bashrc
    PROFILE="$BASHRC" bash -c "$(curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh")"
fi

# nvm is not `set -u` safe
set +u
. "$NVM_DIR/nvm.sh"
nvm install --lts
nvm alias default 'lts/*'
set -u
info "Node $(node --version), npm $(npm --version)"
