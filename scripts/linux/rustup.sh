#!/usr/bin/env bash
# Rust toolchain via rustup

header "Rust (rustup)"

if command -v rustup &>/dev/null || [[ -x "$HOME/.cargo/bin/rustup" ]]; then
    warn "rustup already installed, updating"
    "$HOME/.cargo/bin/rustup" update
else
    info "Installing rustup (stable)"
    # Installer adds `. "$HOME/.cargo/env"` to ~/.bashrc and ~/.profile
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
fi

"$HOME/.cargo/bin/rustup" component add rust-analyzer clippy rustfmt
