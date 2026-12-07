#!/usr/bin/env bash
# Kernel limits for dev work: file watchers (LSPs, Vite/webpack, cargo watch,
# watchexec) hit the default inotify limits on big repos.

header "Kernel tuning (inotify)"

SYSCTL_FILE="/etc/sysctl.d/90-dev.conf"
DESIRED="fs.inotify.max_user_watches = 524288
fs.inotify.max_user_instances = 1024
vm.max_map_count = 262144"

if [[ -f "$SYSCTL_FILE" ]] && [[ "$(cat "$SYSCTL_FILE")" == "$DESIRED" ]]; then
    warn "$SYSCTL_FILE already set"
else
    echo "$DESIRED" | sudo tee "$SYSCTL_FILE" > /dev/null
    sudo sysctl --quiet --load "$SYSCTL_FILE"
    info "Applied $SYSCTL_FILE"
fi
