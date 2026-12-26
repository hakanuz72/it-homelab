#!/usr/bin/env bash
# Puts a backup made by backup.sh back in place.
# Usage: sudo ./restore.sh /path/to/lab-20270110-023000.tar.gz
set -euo pipefail
LAB_DIR="${LAB_DIR:-/opt/lab}"
file="${1:-}"

if [[ ! -f "$file" ]]; then
  echo "Usage: sudo $0 <backup file>" >&2
  exit 1
fi
file="$(readlink -f "$file")"
contents="$(tar -tzf "$file")" || { echo "That file is damaged. Nothing was changed." >&2; exit 1; }
if ! grep -q '^data/kuma/' <<< "$contents"; then
  echo "That file has no data/kuma folder, so it isn't a lab backup. Nothing was changed." >&2
  exit 1
fi

cd "$LAB_DIR"
stamp="$(date +%Y%m%d-%H%M%S)"
docker compose stop uptime-kuma
# Keep what is there now, in case the wrong backup was picked. The backup holds
# the settings file as well as the monitoring data, so keep a copy of both.
if [[ -d data/kuma ]]; then mv data/kuma "data/kuma-before-restore-$stamp"; fi
if [[ -f lab.env ]]; then cp -p lab.env "lab.env.before-restore-$stamp"; fi
tar -xzf "$file"
docker compose up -d uptime-kuma
echo "Restored from $file"
