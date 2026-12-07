#!/usr/bin/env bash
# Same infra tools as macOS (k9s, krew + plugins, lazydocker) via Linux Homebrew

command -v brew &>/dev/null || eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
source "$SCRIPT_DIR/scripts/infra-tools.sh"
