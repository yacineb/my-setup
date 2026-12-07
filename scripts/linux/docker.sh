#!/usr/bin/env bash
# Docker Engine + compose plugin from the official Docker apt repo

header "Docker"

if command -v docker &>/dev/null && docker compose version &>/dev/null; then
    warn "Docker already installed ($(docker --version))"
else
    # Remove conflicting distro packages
    for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
        sudo apt-get remove -y "$pkg" &>/dev/null || true
    done

    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
    sudo chmod a+r /etc/apt/keyrings/docker.asc

    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(ubuntu_codename) stable" \
        | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    info "Docker installed ($(docker --version))"
fi

sudo systemctl enable --now docker.service containerd.service

if id -nG "$USER" | grep -qw docker; then
    warn "$USER already in docker group"
else
    sudo usermod -aG docker "$USER"
    info "Added $USER to docker group (log out/in to apply)"
fi

# Cap container log size (default json-file logs grow forever)
if [[ ! -f /etc/docker/daemon.json ]]; then
    sudo tee /etc/docker/daemon.json > /dev/null << 'JSON'
{
  "log-driver": "json-file",
  "log-opts": { "max-size": "10m", "max-file": "3" },
  "features": { "buildkit": true }
}
JSON
    sudo systemctl restart docker
    info "Docker log rotation configured"
else
    warn "/etc/docker/daemon.json exists, leaving it alone"
fi
