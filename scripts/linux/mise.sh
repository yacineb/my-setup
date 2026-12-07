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

# --- Migrate away from nvm and the /usr/local/go tarball ---
backup_rc() {
    [[ -f "$1" ]] && cp "$1" "$1.bak.$(date +%Y%m%d-%H%M%S)"
}

if [[ -d "$HOME/.nvm" ]]; then
    info "Migrating from nvm"
    # Reinstall real global npm packages (skip npm/corepack and dangling links)
    NVM_GLOBALS=()
    for mod in "$HOME"/.nvm/versions/node/*/lib/node_modules/*; do
        name="$(basename "$mod")"
        [[ "$name" == npm || "$name" == corepack ]] && continue
        [[ -e "$mod/package.json" ]] || continue
        [[ -L "$mod" ]] && continue
        NVM_GLOBALS+=("$name")
    done
    if [[ ${#NVM_GLOBALS[@]} -gt 0 ]]; then
        info "Reinstalling global npm packages: ${NVM_GLOBALS[*]}"
        "$MISE" exec node -- npm install -g "${NVM_GLOBALS[@]}" || warn "Some globals failed to reinstall"
    fi
    rm -rf "$HOME/.nvm"
    info "Removed ~/.nvm"
fi
if grep -q 'NVM_DIR' "$BASHRC" 2>/dev/null; then
    backup_rc "$BASHRC"
    sed -i -e '/^export NVM_DIR="\$HOME\/\.nvm"$/d' \
           -e '/\$NVM_DIR\/nvm\.sh/d' \
           -e '/\$NVM_DIR\/bash_completion/d' "$BASHRC"
    info "Removed nvm lines from $BASHRC"
fi

if [[ -d /usr/local/go ]]; then
    if sudo rm -rf /usr/local/go; then
        info "Removed /usr/local/go"
    else
        warn "Could not remove /usr/local/go — run: sudo rm -rf /usr/local/go"
    fi
fi
for rc in "$BASHRC" "$HOME/.profile"; do
    if grep -q '/usr/local/go/bin' "$rc" 2>/dev/null; then
        backup_rc "$rc"
        # The "# go" case-block written by the Go installer docs, then any stray PATH lines
        perl -0pi -e 's/# go\ncase ":\$PATH:" in\n\s*\*:\/usr\/local\/go\/bin:\*\) ;;\n\s*\*\) export PATH="\$PATH:\/usr\/local\/go\/bin" ;;\nesac\n//' "$rc"
        sed -i '\#^export PATH=.*/usr/local/go/bin[^:]*$#d' "$rc"
        info "Removed /usr/local/go PATH lines from $rc"
    fi
done
