#!/usr/bin/env bash
# Tells Uptime Kuma how full the system disk is. Run every 5 minutes by a timer.
set -euo pipefail
# shellcheck source=scripts/common.sh
source "$(dirname "$(readlink -f "$0")")/common.sh"

limit="${DISK_LIMIT_PERCENT:-85}"
target="${DISK_TARGET:-/}"
used="$(df --output=pcent "$target" | tail -n 1 | tr -dc '0-9')"

if (( used >= limit )); then
  echo "PROBLEM: $target is ${used}% full (limit ${limit}%)."
  push_kuma "${KUMA_PUSH_DISK:-}" down "Disk ${used}% full"
else
  echo "OK: $target is ${used}% full (limit ${limit}%)."
  push_kuma "${KUMA_PUSH_DISK:-}" up "Disk ${used}% full"
fi
