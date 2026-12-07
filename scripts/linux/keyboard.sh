#!/usr/bin/env bash
# French keyboard layout (AZERTY) for KDE Plasma (Wayland), SDDM and TTY.
# Override the variant: KB_VARIANT=mac ./setup-linux.sh keyboard
#   (e.g. "" = standard AZERTY, "mac" = Apple keyboard, "oss", "azerty")

header "Keyboard (French)"

KB_LAYOUT="fr"
KB_MODEL="${KB_MODEL:-pc105}"
# Default: keep the variant currently configured system-wide
if [[ -f /etc/default/keyboard ]]; then
    KB_VARIANT="${KB_VARIANT-$(. /etc/default/keyboard; echo "${XKBVARIANT:-}")}"
else
    KB_VARIANT="${KB_VARIANT-$(localectl status | awk -F': ' '/X11 Variant/ {print $2}')}"
fi

info "Layout: $KB_LAYOUT, variant: ${KB_VARIANT:-<standard>}"

# System-wide: SDDM login screen, new users, and the virtual console
if [[ -f /etc/default/keyboard ]] && (. /etc/default/keyboard;
        [[ "${XKBMODEL:-}" == "$KB_MODEL" && "${XKBLAYOUT:-}" == "$KB_LAYOUT" && "${XKBVARIANT:-}" == "$KB_VARIANT" ]]); then
    info "System keyboard already set in /etc/default/keyboard, skipping"
elif [[ -f /etc/default/keyboard ]]; then
    # Debian/Ubuntu: localed refuses set-x11-keymap; /etc/default/keyboard is the source of truth
    sudo sed -i \
        -e "s/^XKBMODEL=.*/XKBMODEL=\"$KB_MODEL\"/" \
        -e "s/^XKBLAYOUT=.*/XKBLAYOUT=\"$KB_LAYOUT\"/" \
        -e "s/^XKBVARIANT=.*/XKBVARIANT=\"$KB_VARIANT\"/" \
        /etc/default/keyboard
    # Apply to the virtual console (no-op / harmless outside a TTY)
    command -v setupcon >/dev/null && sudo setupcon --keyboard-only --force 2>/dev/null || true
else
    sudo localectl set-x11-keymap "$KB_LAYOUT" "$KB_MODEL" "$KB_VARIANT"
    sudo localectl set-keymap "$KB_LAYOUT${KB_VARIANT:+-$KB_VARIANT}" 2>/dev/null \
        || sudo localectl set-keymap "$KB_LAYOUT"
fi

# KDE Plasma session (Wayland reads its layout from kxkbrc, not localectl)
KWRITE="$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)"
if [[ -n "$KWRITE" ]]; then
    "$KWRITE" --file kxkbrc --group Layout --key Use true
    "$KWRITE" --file kxkbrc --group Layout --key LayoutList "$KB_LAYOUT"
    "$KWRITE" --file kxkbrc --group Layout --key VariantList "$KB_VARIANT"
    "$KWRITE" --file kxkbrc --group Layout --key Model "$KB_MODEL"
    # Ask KWin to reload the layout now (no-op if not in a Plasma session)
    dbus-send --session --type=signal /Layouts org.kde.keyboard.reloadConfig 2>/dev/null || true
    info "KDE layout set (takes full effect after re-login)"
else
    warn "kwriteconfig not found — set the layout in System Settings > Keyboard"
fi
