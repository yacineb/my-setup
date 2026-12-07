#!/usr/bin/env bash
# uv — Python package/project manager

header "uv"

if command -v uv &>/dev/null || [[ -x "$HOME/.local/bin/uv" ]]; then
    warn "uv already installed, updating"
    "$HOME/.local/bin/uv" self update 2>/dev/null || uv self update || true
else
    info "Installing uv"
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi
