#!/usr/bin/env bash
# Prerequisites needed by the other steps (always runs first).
# Only installs what is missing, so re-runs are fast.

header "Prerequisites"

BASE_PKGS=(
    # Download / TLS / repo management
    ca-certificates curl wget gnupg lsb-release apt-transport-https
    software-properties-common
    # Archives
    tar gzip bzip2 xz-utils zstd zip unzip p7zip-full
    # Build toolchain (gcc, g++, make, libc-dev) + common build tools
    build-essential cmake pkg-config autoconf automake libtool
    # Common dev headers (Rust crates, Python builds, Node native modules)
    libssl-dev zlib1g-dev libffi-dev libbz2-dev libreadline-dev
    libsqlite3-dev liblzma-dev libncurses-dev
    # Misc
    git file procps dbus gawk make
)

MISSING=()
for pkg in "${BASE_PKGS[@]}"; do
    dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" \
        || MISSING+=("$pkg")
done

if [[ ${#MISSING[@]} -eq 0 ]]; then
    warn "All prerequisites already installed"
else
    info "Installing: ${MISSING[*]}"
    sudo apt-get update
    sudo apt-get install -y "${MISSING[@]}"
fi

# Sanity check: tools the other steps rely on
for cmd in curl wget tar gzip unzip gcc make git gpg; do
    command -v "$cmd" &>/dev/null || { err "Missing required command: $cmd"; exit 1; }
done
info "Prerequisites OK"

# ~/.local/bin: user binaries (mise, uv, claude, ...) must exist and be on PATH
mkdir -p "$HOME/.local/bin"
append_block "$BASHRC" "local-bin" << 'BLOCK'
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) export PATH="$HOME/.local/bin:$PATH" ;;
esac
BLOCK
export PATH="$HOME/.local/bin:$PATH"
