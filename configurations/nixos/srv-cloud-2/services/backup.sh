#!/usr/bin/env bash
set -euo pipefail
umask 077

health="${STATE_DIRECTORY:?}/backup.json"
restart="${RUNTIME_DIRECTORY:?}/restart-forgejo"

fail() {
  echo "$*" >&2
  exit 1
}

record_status() (
  local previous="" tmp
  if [[ -f $health ]]; then
    previous=$(jq -r '.lastSuccess // empty' "$health")
  fi

  tmp=$(mktemp "$health.XXXXXX")
  trap 'rm -f -- "$tmp"' EXIT

  jq -n --arg status "$1" --arg previous "$previous" '
    (now | todateiso8601) as $time |
    {
      status: $status,
      updatedAt: $time,
      lastSuccess: (if $status == "success" then $time
                    elif $previous == "" then null
                    else $previous end)
    }' >"$tmp"
  mv -T "$tmp" "$health"
  trap - EXIT
)

start_forgejo() {
  # A cancelled backup may still have a pending stop job.
  timeout 120s systemctl start forgejo.service || return 1
  systemctl is-active --quiet forgejo.service || return 1
  rm "$restart"
}

finish() {
  # ExecStopPost also runs if systemd kills the preparation process.
  if [[ -e $restart ]] && ! start_forgejo; then
    record_status failed
    fail "Failed to bring Forgejo back online"
  fi

  if [[ ${SERVICE_RESULT:-} == success && -e $RUNTIME_DIRECTORY/completed ]]; then
    record_status success
  else
    record_status failed
  fi
}

check_space() {
  local source_size stage_size largest_file available required
  source_size=$(du -sb "$source" | cut -f1)
  stage_size=$(du -sb "$stage" | cut -f1)
  largest_file=$(find "$source" -type f -printf '%s\n' | jq -n 'reduce inputs as $size (0; [., $size] | max)')
  available=$(df -B1 --output=avail "$stage" | tail -1)

  # rsync writes a temporary copy before replacing an existing file.
  required=$((largest_file + 256 * 1024 * 1024))
  if ((source_size > stage_size)); then
    required=$((required + source_size - stage_size))
  fi
  ((available >= required)) || fail "Insufficient free space for Forgejo staging"
}

stop_forgejo() {
  local state deadline=$((SECONDS + 120))
  [[ $(systemctl show -P LoadState forgejo.service) == loaded ]] ||
    fail "Cannot load forgejo.service"
  while true; do
    state=$(systemctl show -P ActiveState forgejo.service)
    case "$state" in
    active)
      touch "$restart"
      timeout 120s systemctl --job-mode=fail stop forgejo.service
      return
      ;;
    inactive) return ;;
    activating | reloading | deactivating | refreshing)
      ((SECONDS < deadline)) || fail "Timed out waiting for Forgejo ($state)"
      sleep 2
      ;;
    *) fail "Unexpected Forgejo state ($state)" ;;
    esac
  done
}

copy_forgejo() {
  local stopped_at
  stop_forgejo
  stopped_at=$(systemctl show -P InactiveEnterTimestampMonotonic forgejo.service)
  [[ -n $stopped_at && $(systemctl show -P ActiveState forgejo.service) == inactive ]] ||
    fail "Forgejo did not stop"

  timeout --kill-after=15s 10m rsync --archive --checksum --delete "$source/" "$stage/"

  # Detect a start followed by another stop during the copy.
  [[ $(systemctl show -P ActiveState forgejo.service) == inactive &&
    $(systemctl show -P InactiveEnterTimestampMonotonic forgejo.service) == "$stopped_at" ]] ||
    fail "Forgejo changed state during the copy"
  if [[ -e $restart ]]; then
    start_forgejo || fail "Failed to restart Forgejo"
  fi
}

check_forgejo() {
  local db="$stage/data/forgejo.db" key repo
  [[ $(sqlite3 -readonly "$db" 'PRAGMA quick_check;') == ok ]] ||
    fail "Forgejo SQLite check failed"
  for key in secret_key internal_token oauth2_jwt_secret; do
    [[ -s $stage/custom/conf/$key ]] || fail "Missing Forgejo key: $key"
  done

  [[ -d $stage/repositories ]] || fail "Missing Forgejo repository directory"
  sqlite3 -readonly "$db" "
    SELECT u.lower_name || '/' || r.lower_name || '.git'
    FROM repository r LEFT JOIN user u ON u.id = r.owner_id;
  " >"$RUNTIME_DIRECTORY/repos"
  while IFS= read -r repo; do
    [[ -n $repo && -s $stage/repositories/$repo/HEAD ]] ||
      fail "Missing Forgejo repository: $repo"
  done <"$RUNTIME_DIRECTORY/repos"
}

case "$1" in
prepare)
  source=$2
  stage=$3
  dump=$4
  record_status running
  : "${RESTIC_REPOSITORY:?}" "${AWS_ACCESS_KEY_ID:?}" "${AWS_SECRET_ACCESS_KEY:?}"
  timeout 2m restic cat config --no-lock >/dev/null

  systemctl start postgresqlBackup-atuin.service
  size=$(gzip -dc "$dump" | wc -c)
  ((size > 0)) || fail "Empty Atuin dump"

  install -d -m 0700 "$(dirname "$stage")"
  mkdir -p "$stage"
  check_space
  copy_forgejo
  check_forgejo
  ;;
finish) finish ;;
*) fail "Expected prepare or finish" ;;
esac
