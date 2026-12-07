#!/usr/bin/env bash
# Same git setup as macOS (delta, ec merge tool, worktree aliases) + sane defaults

source "$SCRIPT_DIR/scripts/git-delta.sh"

header "Git defaults"

git config --global init.defaultBranch main
git config --global pull.rebase true
git config --global rebase.autoStash true
git config --global push.autoSetupRemote true
git config --global fetch.prune true
git config --global rerere.enabled true
git config --global diff.algorithm histogram
git config --global branch.sort -committerdate
git config --global core.editor hx
info "Git defaults set"

if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
    warn "No SSH key found. Create one with:"
    echo "    ssh-keygen -t ed25519 -C \"\$(git config user.email)\" && gh ssh-key add ~/.ssh/id_ed25519.pub"
fi
