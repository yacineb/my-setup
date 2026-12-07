#!/usr/bin/env bash
# Bash convenience layer:
#   - Starship prompt (same config as macOS, from scripts/starship.sh)
#   - ble.sh: fish/zsh-like autosuggestions, syntax highlighting, menu completion
#   - zoxide: `z foo` jumps to the best match, `zi` = interactive picker
#   - smart completion: case-insensitive, cycles through matches, fixes typos in cd
#   - history: big shared history + atuin (Ctrl+R full-screen search, Up = this dir)
#   - fzf: Ctrl+T files, Alt+C cd into subdir, `**<Tab>` fuzzy completion

header "Shell (bash) conveniences"

# --- Starship config (identical to macOS) ---
mkdir -p "$HOME/.config"
source "$SCRIPT_DIR/scripts/starship.sh"
info "Starship config written"

# --- ble.sh ---
BLESH="$HOME/.local/share/blesh/ble.sh"
if [[ -f "$BLESH" ]]; then
    warn "ble.sh already installed"
else
    info "Installing ble.sh"
    tmp="$(mktemp -d)"
    # Prebuilt nightly: no gawk/make needed
    curl -fsSL https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz -o "$tmp/ble.tar.xz"
    tar -xJf "$tmp/ble.tar.xz" -C "$tmp"
    bash "$tmp"/ble-nightly*/ble.sh --install "$HOME/.local/share"
    rm -rf "$tmp"
fi

# --- Readline: smart completion (also used outside ble.sh) ---
append_block "$HOME/.inputrc" "dev-inputrc" << 'BLOCK'
$include /etc/inputrc
set completion-ignore-case on
set completion-map-case on
set show-all-if-ambiguous on
set menu-complete-display-prefix on
set mark-symlinked-directories on
set colored-stats on
set colored-completion-prefix on
set visible-stats on
# Tab / Shift+Tab cycle through matches
TAB: menu-complete
"\e[Z": menu-complete-backward
# Up/Down search history by what's already typed
"\e[A": history-search-backward
"\e[B": history-search-forward
BLOCK

# --- atuin (via mise if not already installed, e.g. by the brew step) ---
if ! command -v atuin &>/dev/null && ! "$HOME/.local/bin/mise" which atuin &>/dev/null; then
    if [[ -x "$HOME/.local/bin/mise" ]]; then
        info "Installing atuin with mise"
        "$HOME/.local/bin/mise" use -g atuin@latest
        eval "$("$HOME/.local/bin/mise" env -s bash)"
    else
        warn "atuin not found — run the brew or mise step first"
    fi
fi

# --- atuin config ---
ATUIN_CFG="$HOME/.config/atuin/config.toml"
if [[ ! -f "$ATUIN_CFG" ]]; then
    mkdir -p "$(dirname "$ATUIN_CFG")"
    cat > "$ATUIN_CFG" << 'ATUIN'
style = "compact"
inline_height = 20
enter_accept = false
search_mode = "fuzzy"
filter_mode = "global"
# Up arrow: only commands run in this directory
filter_mode_shell_up_key_binding = "directory"
show_preview = true
update_check = false
# Local only — run `atuin register` / `atuin login` to sync across machines
auto_sync = false
ATUIN
    info "Wrote $ATUIN_CFG"
fi
if command -v atuin &>/dev/null && [[ ! -f "$HOME/.local/share/atuin/.imported" ]]; then
    atuin import auto && mkdir -p "$HOME/.local/share/atuin" && touch "$HOME/.local/share/atuin/.imported"
fi

# --- .bashrc block (guards skip anything already initialized earlier) ---
append_block "$BASHRC" "dev-shell" << 'BLOCK'
if [[ $- == *i* ]]; then
    # ble.sh: autosuggestions (→ or Ctrl+F to accept), syntax highlighting
    [[ -f ~/.local/share/blesh/ble.sh ]] && source ~/.local/share/blesh/ble.sh --noattach

    # History: large, shared between terminals, no dupes
    HISTSIZE=100000
    HISTFILESIZE=200000
    HISTCONTROL=ignoreboth:erasedups
    HISTTIMEFORMAT="%F %T  "
    shopt -s histappend cmdhist

    # Navigation: type a dir name to cd, fix typos, ** globbing
    shopt -s autocd cdspell dirspell globstar checkwinsize

    command -v starship >/dev/null && [[ -z ${STARSHIP_SHELL-} ]] && eval "$(starship init bash)"
    command -v zoxide >/dev/null && ! declare -F __zoxide_z >/dev/null && eval "$(zoxide init bash)"
    if command -v fzf >/dev/null && ! declare -F __fzf_history__ >/dev/null; then
        source <(fzf --bash 2>/dev/null) 2>/dev/null
    fi
    export FZF_DEFAULT_COMMAND="fd --type f --hidden --exclude .git"
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND="fd --type d --hidden --exclude .git"
    export FZF_DEFAULT_OPTS="--height 40% --layout reverse --border"

    command -v direnv >/dev/null && eval "$(direnv hook bash)"
    # atuin last so it owns Ctrl+R / Up
    command -v atuin >/dev/null && eval "$(atuin init bash)"

    [[ ${BLE_VERSION-} ]] && ble-attach
fi
BLOCK
