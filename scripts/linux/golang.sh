#!/usr/bin/env bash
# Go — official tarball into /usr/local/go (upgrades if a newer version exists)

header "Go"

case "$(uname -m)" in
    x86_64)  GO_ARCH=amd64 ;;
    aarch64) GO_ARCH=arm64 ;;
    *) err "Unsupported arch $(uname -m)"; return 1 ;;
esac

GO_LATEST="$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)"
GO_CURRENT="$(/usr/local/go/bin/go env GOVERSION 2>/dev/null || echo none)"

if [[ "$GO_CURRENT" == "$GO_LATEST" ]]; then
    warn "Go already at $GO_LATEST"
else
    info "Installing $GO_LATEST (current: $GO_CURRENT)"
    tmp="$(mktemp -d)"
    curl -fsSL "https://go.dev/dl/${GO_LATEST}.linux-${GO_ARCH}.tar.gz" -o "$tmp/go.tgz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "$tmp/go.tgz"
    rm -rf "$tmp"
fi

if ! grep -q '/usr/local/go/bin' "$BASHRC" 2>/dev/null; then
    append_block "$BASHRC" "golang" << 'BLOCK'
export PATH="$PATH:/usr/local/go/bin:$HOME/go/bin"
BLOCK
else
    warn "Go PATH already in $BASHRC"
fi
