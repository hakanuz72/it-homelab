#!/usr/bin/env bash
# Backs up the monitoring data and settings, checks the file opens, keeps the
# newest few, and only then tells Uptime Kuma that the backup worked.
set -euo pipefail
umask 077
# shellcheck source=scripts/common.sh
source "$(dirname "$(readlink -f "$0")")/common.sh"

dest="${BACKUP_DIR:-/var/backups/lab}"
keep="${BACKUP_KEEP:-7}"
if ! [[ "$keep" =~ ^[1-9][0-9]*$ ]]; then
  echo "BACKUP_KEEP must be a whole number, 1 or more. It is '$keep'." >&2
  exit 1
fi
file="$dest/lab-$(date +%Y%m%d-%H%M%S).tar.gz"

cd "$LAB_DIR"
mkdir -p "$dest"

# The database must not change while it is copied, so stop monitoring for a few
# seconds. If the backup fails half way, the trap starts it again and removes the
# half-written file, so failed backups can't slowly fill the disk.
start_kuma() { docker compose start uptime-kuma >/dev/null; }
# shellcheck disable=SC2317,SC2329  # the trap below calls it
clean_up() { rm -f -- "$file.part"; start_kuma; }
trap clean_up EXIT
docker compose stop uptime-kuma >/dev/null

tar -czf "$file.part" data/kuma lab.env
tar -tzf "$file.part" >/dev/null      # can it be read back?
mv "$file.part" "$file"

start_kuma
trap - EXIT

# Keep the newest $keep files. The :? makes the script stop rather than delete
# from the wrong place if either name is ever empty.
find "$dest" -maxdepth 1 -name 'lab-*.tar.gz' -printf '%f\n' | sort -r |
  tail -n "+$((keep + 1))" | while read -r old; do rm -- "${dest:?}/${old:?}"; done

size="$(du -h "$file" | cut -f1)"
echo "Backup finished: $file ($size)"

# Uptime Kuma was only just restarted, so give it time to answer.
for attempt in 1 2 3 4 5 6; do
  if push_kuma "${KUMA_PUSH_BACKUP:-}" up "Backup $size"; then exit 0; fi
  echo "Uptime Kuma is not answering yet (try $attempt of 6)."
  sleep "${PUSH_WAIT:-10}"
done
echo "The backup is good, but Uptime Kuma could not be told." >&2
exit 1
