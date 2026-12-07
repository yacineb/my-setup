#!/usr/bin/env bash
# mise — one tool for language runtimes (replaces nvm, Go tarballs, uv installer).
# Global versions live in ~/.config/mise/config.toml; per-project versions in a
# mise.toml, or existing .nvmrc / .python-version / .go-version files.
#
#   mise use node@22        # pin in current project
#   mise use -g go@latest   # change global default
#   mise upgrade            # update everything

header "mise (language runtimes)"

MISE="$HOME/.local/bin/mise"

if [[ -x "$MISE" ]]; then
    warn "mise already installed, updating"
    "$MISE" self-update -y || true
else
    info "Installing mise"
    curl -fsSL https://mise.run | sh
fi

MISE_CFG="$HOME/.config/mise/config.toml"
if [[ ! -f "$MISE_CFG" ]]; then
    mkdir -p "$(dirname "$MISE_CFG")"
    cat > "$MISE_CFG" << 'TOML'
[tools]
node = "lts"
go = "latest"
python = "3.13"
uv = "latest"

[settings]
# Honour .nvmrc, .python-version, .go-version in existing projects
idiomatic_version_file_enable_tools = ["node", "python", "go"]
# In uv projects (uv.lock): create .venv if missing, auto-activate on cd
python.uv_venv_auto = "create|source"
TOML
    info "Wrote $MISE_CFG"
else
    warn "$MISE_CFG exists, leaving it alone"
fi

"$MISE" install --yes
"$MISE" ls --current

append_block "$BASHRC" "mise" << 'BLOCK'
eval "$("$HOME/.local/bin/mise" activate bash)"
# `go install` binaries
export PATH="$PATH:$HOME/go/bin"
BLOCK

# Leftovers from the old nvm / Go tarball setup would shadow or confuse mise
if [[ -d "$HOME/.nvm" ]] || [[ -d /usr/local/go ]]; then
    warn "Old installs found (mise's versions take precedence once activated):"
    [[ -d "$HOME/.nvm" ]] && echo "    ~/.nvm       → remove with: rm -rf ~/.nvm, and delete the NVM_DIR lines in ~/.bashrc"
    [[ -d /usr/local/go ]] && echo "    /usr/local/go → remove with: sudo rm -rf /usr/local/go, and the /usr/local/go/bin PATH lines"
fi
