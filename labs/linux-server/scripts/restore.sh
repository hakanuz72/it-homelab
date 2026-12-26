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
tar -tzf "$file" >/dev/null || { echo "That file is damaged. Nothing was changed." >&2; exit 1; }

cd "$LAB_DIR"
docker compose stop uptime-kuma
# Keep what is there now, in case the wrong backup was picked.
if [[ -d data/kuma ]]; then
  mv data/kuma "data/kuma-before-restore-$(date +%Y%m%d-%H%M%S)"
fi
tar -xzf "$file"
docker compose up -d uptime-kuma
echo "Restored from $file"
