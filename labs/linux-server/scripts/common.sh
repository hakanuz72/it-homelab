#!/usr/bin/env bash
# Shared by the other scripts: settings and the "I am alive" message to Uptime Kuma.
LAB_DIR="${LAB_DIR:-/opt/lab}"
ENV_FILE="${ENV_FILE:-$LAB_DIR/lab.env}"

# Read the settings as plain text, not as commands. A push address contains "&",
# which would break this file if the shell tried to run it.
if [[ -r "$ENV_FILE" ]]; then
  # The "|| [[ -n" part keeps the last line even if the file has no final newline.
  while IFS='=' read -r key value || [[ -n "$key" ]]; do
    case "$key" in
      KUMA_PUSH_DISK | KUMA_PUSH_BACKUP | DISK_LIMIT_PERCENT | BACKUP_DIR | BACKUP_KEEP)
        value="${value%$'\r'}"
        value="${value#\"}"
        value="${value%\"}"
        printf -v "$key" '%s' "$value" ;;
    esac
  done < "$ENV_FILE"
fi

# push_kuma <push address> <up|down> <message>
push_kuma() {
  local url="$1" status="$2" msg="$3"
  if [[ -z "$url" ]]; then
    echo "No push address set, so nothing was sent to Uptime Kuma."
    return 0
  fi
  # Uptime Kuma shows an address that already ends in ?status=up&msg=OK&ping=
  # Drop that part so either form can be pasted into lab.env.
  url="${url%%\?*}"
  curl --fail --silent --show-error --max-time 10 --get "$url" \
    --data-urlencode "status=$status" --data-urlencode "msg=$msg" >/dev/null
}
