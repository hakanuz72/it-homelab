#!/usr/bin/env bash
# Runs the backup, restore and disk scripts against stand-ins for Docker and the
# monitoring server. Nothing outside a temporary folder is touched.
# Usage: ./tests/test-linux.sh
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT
failed=0 count=0

check() { # check <what> <actual> <expected>
  count=$((count + 1))
  if [[ "$2" == "$3" ]]; then echo "ok    $1"; else
    failed=$((failed + 1)); printf 'FAIL  %s\n        expected: %s\n        actual:   %s\n' "$1" "$3" "$2"
  fi
}

mkdir -p "$work/bin"
cat > "$work/bin/docker" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$work/docker.log"
EOF
cat > "$work/bin/curl" <<EOF
#!/usr/bin/env bash
echo "\$*" >> "$work/curl.log"
EOF
cat > "$work/bin/tar" <<EOF
#!/usr/bin/env bash
if [[ -e "$work/disk-full" && "\$1" == -czf ]]; then echo half > "\$2"; exit 1; fi
PATH="\${PATH#*:}" exec tar "\$@"
EOF
chmod +x "$work"/bin/*
export PATH="$work/bin:$PATH" LAB_DIR="$work/lab" PUSH_WAIT=0
unset KUMA_PUSH_DISK KUMA_PUSH_BACKUP DISK_LIMIT_PERCENT BACKUP_DIR BACKUP_KEEP
scripts="$root/labs/linux-server/scripts"

fresh() {
  rm -rf -- "$work/lab" "$work/out" "$work/docker.log" "$work/curl.log" "$work/disk-full"
  mkdir -p "$work/lab/data/kuma"
  echo original > "$work/lab/data/kuma/kuma.db"
  # No newline at the end, as many editors leave it.
  printf 'KUMA_PUSH_DISK=http://kuma/push/a?status=up&msg=OK\nKUMA_PUSH_BACKUP=http://kuma/push/b\nBACKUP_DIR=%s\nBACKUP_KEEP=2' "$work/out" > "$work/lab/lab.env"
}
quiet() { "$@" >/dev/null 2>&1; }
files() { find "$1" -mindepth 1 -maxdepth 1 | wc -l; }

echo "Backup"
fresh
mkdir -p "$work/out"
touch "$work/out/lab-20200101-000000.tar.gz" "$work/out/lab-20200102-000000.tar.gz"
quiet "$scripts/backup.sh"; check "succeeds" "$?" 0
check "keeps the newest 2, using the last line of lab.env" "$(files "$work/out")" 2
check "deletes the oldest" "$([[ -e "$work/out/lab-20200101-000000.tar.gz" ]] && echo there || echo gone)" gone
check "monitoring is stopped, then started" "$(tr '\n' '|' < "$work/docker.log")" "compose stop uptime-kuma|compose start uptime-kuma|"
check "reports to the backup monitor" "$(grep -c 'http://kuma/push/b ' "$work/curl.log")" 1

fresh; touch "$work/disk-full"
quiet "$scripts/backup.sh"; check "a failed backup is an error" "$?" 1
check "a failed backup leaves no half-written file" "$(files "$work/out")" 0
check "monitoring is started again" "$(tail -n 1 "$work/docker.log")" "compose start uptime-kuma"
check "a failed backup is not reported as good" "$([[ -e "$work/curl.log" ]] && echo sent || echo silent)" silent

fresh; sed -i 's/BACKUP_KEEP=2/BACKUP_KEEP=0/' "$work/lab/lab.env"
quiet "$scripts/backup.sh"; check "refuses to keep 0 backups" "$?" 1

echo "Restore"
fresh
quiet "$scripts/backup.sh"
backup="$(find "$work/out" -name 'lab-*.tar.gz')"
echo changed > "$work/lab/data/kuma/kuma.db"; echo "DISK_LIMIT_PERCENT=70" > "$work/lab/lab.env"
quiet "$scripts/restore.sh" "$backup"; check "succeeds" "$?" 0
check "the data is back" "$(cat "$work/lab/data/kuma/kuma.db")" original
check "the data from before is kept" "$(cat "$work"/lab/data/kuma-before-restore-*/kuma.db)" changed
check "the settings from before are kept" "$(cat "$work"/lab/lab.env.before-restore-*)" "DISK_LIMIT_PERCENT=70"

fresh
echo hello > "$work/note.txt"; tar -czf "$work/wrong.tar.gz" -C "$work" note.txt
quiet "$scripts/restore.sh" "$work/wrong.tar.gz"; check "refuses a file that isn't a lab backup" "$?" 1
check "a refusal leaves the data alone" "$(cat "$work/lab/data/kuma/kuma.db")" original
echo broken > "$work/broken.tar.gz"
quiet "$scripts/restore.sh" "$work/broken.tar.gz"; check "refuses a damaged file" "$?" 1

echo "Disk check"
fresh
quiet env DISK_TARGET="$work" "$scripts/check-disk.sh"
check "drops the extra part of a pasted push address" "$(grep -c 'http://kuma/push/a --data' "$work/curl.log")" 1
fresh; printf '\nDISK_LIMIT_PERCENT=0' >> "$work/lab/lab.env"
quiet env DISK_TARGET="$work" "$scripts/check-disk.sh"
check "over the limit is reported as down" "$(grep -c 'status=down' "$work/curl.log")" 1

printf '\n%d of %d passed\n' $((count - failed)) "$count"
exit $((failed > 0))
