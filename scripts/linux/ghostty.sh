#!/usr/bin/env bash
# Ghostty: Ctrl+C / Ctrl+V for copy/paste (Ghostty itself is assumed installed)
#
# - ctrl+c copies ONLY when text is selected ("performable:"), otherwise it
#   still sends SIGINT, so interrupting commands keeps working.
# - ctrl+v pastes. (Use ctrl+shift+v if a TUI needs the literal ctrl+v.)
# Ghostty matches keybinds on the layout's character, so this works on AZERTY.

header "Ghostty clipboard keys"

GHOSTTY_DIR="$HOME/.config/ghostty"
mkdir -p "$GHOSTTY_DIR"

# Ghostty loads both `config` and `config.ghostty`; prefer whichever has content
if [[ -s "$GHOSTTY_DIR/config" ]]; then
    GHOSTTY_CFG="$GHOSTTY_DIR/config"
else
    GHOSTTY_CFG="$GHOSTTY_DIR/config.ghostty"
fi

append_block "$GHOSTTY_CFG" "ghostty-clipboard-keys" << 'BLOCK'
keybind = performable:ctrl+c=copy_to_clipboard
keybind = ctrl+v=paste_from_clipboard
keybind = ctrl+shift+c=copy_to_clipboard
keybind = ctrl+shift+v=paste_from_clipboard
BLOCK

if command -v ghostty &>/dev/null; then
    if ghostty +validate-config --config-file="$GHOSTTY_CFG"; then
        info "Ghostty config valid"
    else
        err "Ghostty config has errors — check $GHOSTTY_CFG"
    fi
fi
