# srv-cloud-2 recovery

## Test a snapshot

Run this test on `srv-cloud-2` or a [provisioned replacement](README.md#provisioning).
The test does not stop services or change the backup schedule.
Use one Bash session. Select a recent snapshot for a test or a trusted snapshot from before the incident for recovery.

```bash
sudo -i nix shell nixpkgs#sqlite -c bash --norc
set -euo pipefail
cd /
restic-services-r2 snapshots --host srv-cloud-2 --tag services
```

Replace `SNAPSHOT_ID` with the selected ID. The shell removes the temporary copy on exit.

```bash
restore=$(mktemp -d /var/tmp/services.XXXXXXXX)
trap 'rm -rf -- "$restore"' EXIT
restic-services-r2 restore SNAPSHOT_ID --target "$restore" --verify
backup="$restore/var/backup"
forgejo="$backup/restic-stage/forgejo"
dump="$backup/postgresql/atuin.sql.gz"
```

Check the Forgejo database, secrets and Git objects. Compare the counts with the expected repositories.
A wiki has its own Git directory. Zero directories means that no Git objects were tested.

```bash
db="$forgejo/data/forgejo.db"
test "$(sqlite3 -readonly "$db" "PRAGMA integrity_check")" = ok
for key in secret_key internal_token oauth2_jwt_secret; do
  test -s "$forgejo/custom/conf/$key"
done
test -d "$forgejo/repositories"
shopt -s nullglob
repos=("$forgejo"/repositories/*/*.git)
echo "Git directories (including wikis): ${#repos[@]}"
sqlite3 -readonly -header "$db" "SELECT count(*) AS repositories FROM repository"
for repo in "${repos[@]}"; do
  git -c safe.directory="$repo" -C "$repo" fsck --full --no-dangling
done
```

Import Atuin into a disposable PostgreSQL cluster with a private socket and no TCP listener.
The [dump creates the database](https://www.postgresql.org/docs/17/app-pgdump.html#APP-PGDUMP-OPTIONS), so connect to `postgres` first.
Check the user and sync record counts against the snapshot date.

```bash
gzip -dc "$dump" | systemd-run --quiet --wait --pipe --collect \
  -p DynamicUser=yes -p PrivateNetwork=yes -p PrivateTmp=yes \
  --setenv=PATH=/run/current-system/sw/bin /run/current-system/sw/bin/bash -eu -c '
    export PGHOST=/tmp PGPORT=55432 PGUSER=postgres
    initdb -D /tmp/db -U postgres --auth-local=trust --auth-host=reject --no-instructions
    pg_ctl -D /tmp/db -l /tmp/server.log -o "-k /tmp -p 55432 -c listen_addresses=" -w start
    trap "pg_ctl -D /tmp/db -m fast -w stop" EXIT
    createuser atuin
    psql -Xq -v ON_ERROR_STOP=1 -d postgres -o /dev/null
    psql -X -U atuin -d atuin -c "SELECT count(*) AS users FROM users; SELECT count(*) AS records FROM store;"
  '
```

**For a test, run `exit` here.** Continue only on a replacement server after all checks pass.

## Recover on a replacement server

Keep the same shell open. Wait for any running backup to finish.
Stop if `/var/lib/forgejo.before-restore` or the database `atuin_before_restore` already exists.

```bash
systemctl stop restic-backups-services-r2.timer
test "$(systemctl show -P ActiveState restic-backups-services-r2.service)" = inactive
systemctl stop caddy forgejo atuin
mv -T /var/lib/forgejo /var/lib/forgejo.before-restore
rsync -a --chown=forgejo:forgejo "$forgejo/" /var/lib/forgejo/
sudo -u postgres psql -X -d postgres -c 'ALTER DATABASE atuin RENAME TO atuin_before_restore'
gzip -dc "$dump" | sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d postgres
systemctl start forgejo atuin caddy
for unit in forgejo atuin caddy; do systemctl is-active "$unit"; done
```

From a tailnet client, sign in to Forgejo and clone an existing repository if available.
Run `atuin sync` with the original client key and check for a known history entry.
After verification, run `systemctl start restic-backups-services-r2.timer` and `exit`.
Delete the pre-restore copies when you no longer need them.

If recovery fails, keep backups paused. Stop the three services and move any partial replacements aside.
Restore the original names of `/var/lib/forgejo.before-restore` and `atuin_before_restore` if you renamed them.
Restart the services.
