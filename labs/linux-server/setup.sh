#!/usr/bin/env bash
# Builds the whole lab server from a fresh Ubuntu Server install.
# Safe to run again: it only changes what is not already right.
# Usage: sudo ./setup.sh
set -euo pipefail

LAB_DIR=/opt/lab
SRC="$(dirname "$(readlink -f "$0")")"
MGMT_NET="${MGMT_NET:-192.168.56.0/24}"

step() { printf '\n== %s\n' "$*"; }

if (( EUID != 0 )); then
  echo "Run this with sudo." >&2
  exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "This script is for Ubuntu. This machine says it is '${ID:-unknown}'." >&2
  exit 1
fi

step "1/6 Updates and basic tools"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get -y upgrade
apt-get -y install ca-certificates curl ufw unattended-upgrades

step "2/6 Docker, from Docker's own package source"
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${UBUNTU_CODENAME:-$VERSION_CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
apt-get update
apt-get -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker

step "3/6 Files in $LAB_DIR"
install -d -m 0755 "$LAB_DIR"
cp -R "$SRC/compose.yaml" "$SRC/nginx" "$SRC/site" "$SRC/scripts" "$LAB_DIR/"
chmod 0755 "$LAB_DIR"/scripts/*.sh
install -d -m 0755 "$LAB_DIR/data/kuma"
if [[ ! -f "$LAB_DIR/lab.env" ]]; then
  install -m 0600 "$SRC/lab.env.example" "$LAB_DIR/lab.env"
fi

step "4/6 Host firewall (ufw)"
ufw default deny incoming
ufw default allow outgoing
ufw allow from "$MGMT_NET" to any port 22 proto tcp comment 'SSH from the server network only'
ufw --force enable

step "5/6 Containers"
cd "$LAB_DIR"
docker compose config --quiet
docker compose pull
docker compose up -d
# nginx only reads its settings when it starts, so a second run needs this to
# pick up a changed default.conf.
docker compose restart intranet

step "6/6 Timers"
install -m 0644 "$SRC"/systemd/lab-*.service "$SRC"/systemd/lab-*.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now lab-disk-check.timer lab-backup.timer

step "Check"
for _ in $(seq 1 20); do
  if curl -fsS http://127.0.0.1/health >/dev/null 2>&1; then
    echo "Intranet answers."
    docker compose ps
    printf '\nDone in %d minutes %d seconds.\n' $((SECONDS / 60)) $((SECONDS % 60))
    exit 0
  fi
  sleep 3
done
echo "The intranet did not answer. Look at: docker compose logs intranet" >&2
exit 1
