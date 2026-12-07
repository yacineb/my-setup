#!/usr/bin/env bash
# Helpers shared by the Linux setup steps

BASHRC="$HOME/.bashrc"

# Append a block to a file once, identified by a marker name.
# Usage: append_block <file> <name> <<'BLOCK' ... BLOCK
append_block() {
    local file="$1" name="$2" begin="# >>> $2 >>>" end="# <<< $2 <<<"
    touch "$file"
    if grep -qF "$begin" "$file"; then
        warn "$name already in $file, skipping"
        cat > /dev/null
        return
    fi
    { echo ""; echo "$begin"; cat; echo "$end"; } >> "$file"
    info "Added $name to $file"
}

# Ubuntu codename (TUXEDO OS is noble-based; VERSION_CODENAME may differ)
ubuntu_codename() {
    . /etc/os-release
    echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}"
}
