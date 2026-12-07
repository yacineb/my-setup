#!/usr/bin/env bash
set -euo pipefail

# =============================================================================
# Linux setup — TUXEDO OS / Ubuntu-based (KDE Plasma, Wayland)
# Assumes Ghostty is already installed.
# Installs: Nerd Font, Homebrew + the same CLI tools as macOS, dev extras,
#           Docker, nvm (+ Node LTS), uv, Go, rustup, infra tools
# Configures: git, bash (starship, ble.sh, zoxide, atuin, fzf), inotify limits, French keyboard, Ghostty (same as macOS
#             + Ctrl+C / Ctrl+V)
#
# Run a subset:   ./setup-linux.sh docker golang
# Steps (base = prerequisites, always run):
#   base fonts brew extras docker nvm uv golang rustup infra git shell sysctl keyboard ghostty
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/common.sh"
source "$SCRIPT_DIR/scripts/linux/lib.sh"

if [[ $EUID -eq 0 ]]; then
    err "Run as your normal user (sudo is used where needed)."
    exit 1
fi

ALL_STEPS=(base fonts brew extras docker nvm uv golang rustup infra git shell sysctl keyboard ghostty)
STEPS=("$@")
[[ ${#STEPS[@]} -eq 0 ]] && STEPS=("${ALL_STEPS[@]}")

# Prerequisites always run first, even for a subset of steps
[[ " ${STEPS[*]} " == *" base "* ]] || STEPS=(base "${STEPS[@]}")

for step in "${STEPS[@]}"; do
    file="$SCRIPT_DIR/scripts/linux/$step.sh"
    if [[ ! -f "$file" ]]; then
        err "Unknown step: $step (available: ${ALL_STEPS[*]})"
        exit 1
    fi
    source "$file"
done

header "Setup complete"
info "Open a new terminal (or run: source ~/.bashrc)"
echo "  - Docker without sudo needs a re-login (docker group)."
echo "  - Ghostty: reload config with ctrl+shift+, or restart it."
