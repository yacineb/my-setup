#!/usr/bin/env bash
# JetBrainsMono Nerd Font (the font the Ghostty config uses; brew casks don't exist on Linux)

header "Fonts"

FONT_DIR="$HOME/.local/share/fonts/JetBrainsMonoNerd"

if fc-list | grep -qi "JetBrainsMono Nerd"; then
    warn "JetBrainsMono Nerd Font already installed"
else
    info "Installing JetBrainsMono Nerd Font"
    tmp="$(mktemp -d)"
    curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz -o "$tmp/font.tar.xz"
    mkdir -p "$FONT_DIR"
    tar -xJf "$tmp/font.tar.xz" -C "$FONT_DIR" --wildcards '*.ttf'
    rm -rf "$tmp"
    fc-cache -f "$FONT_DIR" > /dev/null
    info "Font installed in $FONT_DIR"
fi
