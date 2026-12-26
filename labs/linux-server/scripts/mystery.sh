#!/usr/bin/env bash
# Breaks ONE thing at random on the practice server and does not say what.
#   sudo ./mystery.sh start    break something
#   sudo ./mystery.sh reveal   say what it was
#   sudo ./mystery.sh undo     put it back
# It refuses to run anywhere except a VirtualBox virtual machine.
set -euo pipefail
LAB_DIR="${LAB_DIR:-/opt/lab}"
STATE="${STATE:-/var/lib/lab-mystery}"
FAULTS=(stop_site bad_config fill_disk stop_timers wrong_dns lock_page)

if (( EUID != 0 )); then echo "Run this with sudo." >&2; exit 1; fi
if [[ "$(systemd-detect-virt 2>/dev/null || true)" != "oracle" && "${LAB_TEST:-}" != "1" ]]; then
  echo "This is not a VirtualBox virtual machine, so nothing was changed." >&2
  exit 1
fi
mkdir -p "$STATE"; chmod 700 "$STATE"
cd "$LAB_DIR"

break_it() {
  case "$1" in
    stop_site)   docker compose stop intranet >/dev/null 2>&1 ;;
    bad_config)  cp nginx/default.conf "$STATE/default.conf"
                 sed -i 's/listen 80;/listen 80/' nginx/default.conf
                 docker compose restart intranet >/dev/null 2>&1 ;;
    fill_disk)   local free_kb; free_kb="$(df --output=avail / | tail -n 1)"
                 # Leave about 5% of today's free space, so the server stays usable.
                 fallocate -l "$(( free_kb * 95 / 100 ))KiB" /var/log/app-debug.log.1 ;;
    stop_timers) systemctl disable --now lab-disk-check.timer lab-backup.timer >/dev/null 2>&1 ;;
    wrong_dns)   mkdir -p /etc/systemd/resolved.conf.d
                 printf '[Resolve]\nDNS=192.168.56.99\nDomains=~.\n' > /etc/systemd/resolved.conf.d/50-lab.conf
                 systemctl restart systemd-resolved ;;
    lock_page)   chmod 600 site/index.html ;;
  esac
}
undo_it() {
  case "$1" in
    stop_site)   docker compose up -d intranet >/dev/null 2>&1 ;;
    bad_config)  cp "$STATE/default.conf" nginx/default.conf
                 docker compose restart intranet >/dev/null 2>&1 ;;
    fill_disk)   rm -f /var/log/app-debug.log.1 ;;
    stop_timers) systemctl enable --now lab-disk-check.timer lab-backup.timer >/dev/null 2>&1 ;;
    wrong_dns)   rm -f /etc/systemd/resolved.conf.d/50-lab.conf
                 systemctl restart systemd-resolved ;;
    lock_page)   chmod 644 site/index.html ;;
  esac
}
explain() {
  case "$1" in
    stop_site)   echo "The intranet container was stopped." ;;
    bad_config)  echo "A semicolon was removed from nginx/default.conf, so nginx cannot start." ;;
    fill_disk)   echo "/var/log/app-debug.log.1 was made huge and filled the disk." ;;
    stop_timers) echo "The disk check and backup timers were turned off." ;;
    wrong_dns)   echo "A file in /etc/systemd/resolved.conf.d points DNS at 192.168.56.99, which does not exist." ;;
    lock_page)   echo "site/index.html can only be read by root, so nginx answers 403 Forbidden." ;;
  esac
}

case "${1:-}" in
  start)
    if [[ -f "$STATE/current" ]]; then echo "One is already running. Use reveal or undo first." >&2; exit 1; fi
    pick="${MYSTERY:-${FAULTS[RANDOM % ${#FAULTS[@]}]}}"
    echo "$pick" > "$STATE/current"
    date '+%F %T' > "$STATE/started"
    break_it "$pick"
    echo "Something is now broken. Start your clock and open a ticket." ;;
  reveal)
    [[ -f "$STATE/current" ]] || { echo "Nothing is running." >&2; exit 1; }
    echo "Started $(cat "$STATE/started")"
    explain "$(cat "$STATE/current")" ;;
  undo)
    [[ -f "$STATE/current" ]] || { echo "Nothing is running." >&2; exit 1; }
    undo_it "$(cat "$STATE/current")"
    explain "$(cat "$STATE/current")"
    rm -f "${STATE:?}/current" "${STATE:?}/started" "${STATE:?}/default.conf"
    echo "Put back." ;;
  *) echo "Usage: sudo $0 start|reveal|undo" >&2; exit 1 ;;
esac
