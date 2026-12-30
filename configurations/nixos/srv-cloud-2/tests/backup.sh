#!/usr/bin/env bash
set -euo pipefail

hook=$1
work=$(mktemp -d)
cd "$work"
test -x "$2/systemctl"
export PATH="$2:$PATH"
export STATE_DIRECTORY="$work/health" RUNTIME_DIRECTORY="$work/run"
export RESTIC_REPOSITORY="$work/restic" RESTIC_PASSWORD=test RESTIC_CACHE_DIR="$work/cache"
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test
mkdir health run
restic init

mkdir -p live/{custom/conf,data,repositories/alice/project.git}
echo 'ref: refs/heads/main' >live/repositories/alice/project.git/HEAD
for key in secret_key internal_token oauth2_jwt_secret; do
  echo secret >"live/custom/conf/$key"
done
sqlite3 live/data/forgejo.db "
  CREATE TABLE user(id INTEGER, lower_name TEXT);
  CREATE TABLE repository(owner_id INTEGER, lower_name TEXT);
  INSERT INTO user VALUES (1, 'alice');
  INSERT INTO repository VALUES (1, 'project');
"
echo 'CREATE DATABASE atuin;' >atuin.sql

prepare() {
  : >calls
  bash "$hook" prepare "$work/live" "$work/stage/forgejo" "$work/atuin.sql.gz"
}

echo activating >state
echo active >next-state
echo 123 >stopped-at
prepare
grep -qx active state
grep -q 'stop forgejo.service' calls
test ! -e run/restart-forgejo
jq -e '.status == "running" and .lastSuccess == null' health/backup.json
restic backup stage/forgejo atuin.sql.gz
restic check
restic restore latest --target restored --verify
diff -r live restored/stage/forgejo
cmp atuin.sql.gz restored/atuin.sql.gz
touch run/completed
SERVICE_RESULT=success bash "$hook" finish
rm run/completed
success=$(jq -er 'select(.status == "success") | .lastSuccess' health/backup.json)

expect_failure() {
  if prepare; then
    echo "Expected preparation to fail" >&2
    exit 1
  fi
  SERVICE_RESULT=exit-code bash "$hook" finish
  jq -e --arg success "$success" '.status == "failed" and .lastSuccess == $success' health/backup.json
}

RESTIC_PASSWORD=wrong expect_failure
test ! -s calls
mv atuin.sql saved.sql
touch atuin.sql
expect_failure
test "$(wc -l <calls)" -eq 1
mv saved.sql atuin.sql

# Allow 1 MiB of growth, a 3 MiB rsync temporary file and 256 MiB of headroom.
(
  truncate -s 2M stage/forgejo/data/large
  truncate -s 3M live/data/large
  df() {
    echo "$available_bytes"
  }
  export -f df
  export available_bytes=$((260 * 1024 * 1024 - 1))
  expect_failure
  grep -Fx 'start postgresqlBackup-atuin.service' calls
  test "$(wc -l <calls)" -eq 1
  grep -qx active state

  available_bytes=$((260 * 1024 * 1024))
  prepare
  grep -q 'stop forgejo.service' calls
  grep -qx active state
)

echo failed >state
expect_failure
grep -qx failed state
echo inactive >state
prepare
grep -qx inactive state
# A cancelled run may have SERVICE_RESULT=success without ExecStartPost.
SERVICE_RESULT=success bash "$hook" finish
jq -e '.status == "failed"' health/backup.json

echo active >state
echo 456 >next-stop
expect_failure
grep -qx active state

touch block-start
if prepare; then exit 1; fi
test -e run/restart-forgejo
rm block-start
SERVICE_RESULT=timeout bash "$hook" finish
grep -qx active state
test ! -e run/restart-forgejo

mv live/repositories/alice/project.git live/repositories/alice/missing.git
expect_failure
grep -qx active state
mv live/repositories/alice/missing.git live/repositories/alice/project.git
truncate -s 0 live/custom/conf/internal_token
expect_failure
echo secret >live/custom/conf/internal_token
echo corrupt >live/data/forgejo.db
expect_failure
grep -qx active state
