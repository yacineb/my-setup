#!/usr/bin/env bash
# Extra developer tools (Linux side; candidates to add to macOS too)

header "Developer extras"

if ! command -v brew &>/dev/null; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)" 2>/dev/null \
        || { err "Homebrew missing — run: ./setup-linux.sh brew"; exit 1; }
fi

EXTRAS=(
    eza         # modern ls with git status + icons
    btop        # resource monitor
    dust        # visual du
    tealdeer    # tldr — example-first man pages
    xh          # fast httpie-style HTTP client
    yq          # jq for YAML/TOML
    just        # project command runner (Justfile)
    hyperfine   # CLI benchmarking
    direnv      # per-directory env vars (.envrc)
    watchexec   # re-run a command on file changes
    gh          # GitHub CLI
    glow        # render markdown in the terminal (used by md-preview)
    sd          # intuitive sed replacement
    procs       # modern ps
    kubectx     # kubectx + kubens
    helm
    kubernetes-cli
)

for pkg in "${EXTRAS[@]}"; do
    # Skip tools already provided by the system (apt, /usr/local/bin, ...)
    bin="$pkg"
    case "$pkg" in
        tealdeer) bin=tldr ;;
        kubernetes-cli) bin=kubectl ;;
    esac
    if command -v "$bin" &>/dev/null; then
        echo "  - $pkg (already available: $(command -v "$bin"))"
    else
        echo "  - $pkg (installing...)"
        brew install "$pkg" || warn "Failed to install $pkg"
    fi
done

tldr --update &>/dev/null || true

append_block "$BASHRC" "dev-extras" << 'BLOCK'
# direnv: load .envrc per directory
command -v direnv >/dev/null && eval "$(direnv hook bash)"
# atuin: searchable shell history (Ctrl+R)
command -v atuin >/dev/null && eval "$(atuin init bash)"
# eza as ls
if command -v eza >/dev/null; then
    alias ls="eza --icons --group-directories-first"
    alias ll="eza -la --icons --git --group-directories-first"
    alias lt="eza --tree --level=2 --icons"
fi
alias top="btop"
BLOCK
