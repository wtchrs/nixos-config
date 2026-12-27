# srv-cloud-2

Run deployment and installation commands from the repository root on your workstation. Replace `SERVER_IP` with the server address.

## Deployment

The ARM server builds its own configuration. Enter the `nixos` password when sudo prompts you.

```bash
nixos-rebuild switch --flake path:.#srv-cloud-2 \
  --build-host nixos@SERVER_IP \
  --target-host nixos@SERVER_IP \
  --sudo --ask-sudo-password
```

## Installation

**Installation erases `/dev/sda`.** Check the target disk against [disko.nix](disko.nix).
Before reinstalling, verify that you can read a recent R2 snapshot with the original Restic password.
Keep off-server copies of that password, the R2 credentials, and the Atuin client encryption key.

Replace `INSTALL_USER` and `KEY_PATH` with the current SSH login and private key path.
For access after reboot, verify your public key in [network-configuration.nix](network-configuration.nix).
For installation only, set `PermitRootLogin = "prohibit-password";` and add `users.users.root.openssh.authorizedKeys.keys = authorizedSshKeys;` there.

```bash
nix run github:nix-community/nixos-anywhere -- \
  --flake path:.#srv-cloud-2 \
  --target-host INSTALL_USER@SERVER_IP \
  -i KEY_PATH \
  --build-on remote \
  --copy-host-keys \
  --print-build-logs
```

To regenerate the [hardware configuration](hardware-configuration.nix) after a hardware change, append `--generate-hardware-config nixos-generate-config ./configurations/nixos/srv-cloud-2/hardware-configuration.nix`.

## Provisioning

After reboot, connect with `ssh root@SERVER_IP`. Run the remaining commands on the server as root.

```bash
passwd nixos
tailscale up
tailscale ip -4
```

Keep the root session open until `sudo -v` succeeds in a separate `nixos` SSH session.
Check that the Tailscale address matches `tailscaleIP` in [caddy.nix](services/caddy.nix) and the DNS records for `git.wtchrs.xyz` and `atuin.wtchrs.xyz`.
Revert both temporary SSH changes and [deploy](#deployment) from the workstation. Continue with `sudo -i` in the `nixos` session.

For a restore, run `systemctl stop restic-backups-services-r2.timer` before installing credentials.
Create these root-owned files with mode `0600`.

| File | Contents |
| --- | --- |
| `/var/lib/acme-secrets/cloudflare.env` | `CF_DNS_API_TOKEN` with [DNS edit and zone read access](https://go-acme.github.io/lego/dns/cloudflare/) for `wtchrs.xyz` |
| `/etc/restic/r2.env` | Repository URL and R2 credentials from the template in [restic.nix](services/restic.nix) |
| `/etc/restic/srv-cloud-2.password` | One line with the repository password |

Run `systemctl restart acme-order-renew-services.service` to request the certificate.
**If restoring a snapshot, skip account creation and go to [Recovery](#recovery).**

For a new installation, start Caddy with `systemctl restart caddy`.
Create the [Forgejo administrator](https://forgejo.org/docs/latest/admin/command-line/) as the `forgejo` user.

```bash
sudo -u forgejo forgejo admin user create --work-path /var/lib/forgejo \
  --username ADMIN_NAME --email ADMIN_EMAIL --admin --random-password
```

Temporarily enable `openRegistration` in [atuin-server.nix](services/atuin-server.nix) and deploy.
Run `atuin register` on a configured client. Disable registration and deploy again.

## Recovery

Use one root Bash session on the replacement server.
Run `restic-services-r2 snapshots --host srv-cloud-2 --tag services` and select a known-good `SNAPSHOT_ID`.

```bash
set -euo pipefail
cd /
restore=$(mktemp -d /var/tmp/services.XXXXXXXX)
restic-services-r2 restore SNAPSHOT_ID --target "$restore"
backup="$restore/var/backup"
test -s "$backup/restic-stage/forgejo/data/forgejo.db"
gzip -t "$backup/postgresql/atuin.sql.gz"
```

Wait for any running backup to finish. The commands below retain the initial service data.
The [PostgreSQL dump](https://www.postgresql.org/docs/current/app-pgdump.html#APP-PGDUMP-OPTIONS) creates `atuin`, so load it through `postgres`.

```bash
systemctl stop caddy forgejo atuin
mv -T /var/lib/forgejo /var/lib/forgejo.before-restore
rsync -a --chown=forgejo:forgejo "$backup/restic-stage/forgejo/" /var/lib/forgejo/
sudo -u postgres psql -X -d postgres -c 'ALTER DATABASE atuin RENAME TO atuin_before_restore'
gzip -dc "$backup/postgresql/atuin.sql.gz" | sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d postgres
systemctl start forgejo atuin caddy
systemctl is-active forgejo atuin caddy
```

From a tailnet client, open an existing Forgejo repository and run `atuin sync`.
After verification, resume backups with `systemctl start restic-backups-services-r2.timer`.
Remove the temporary restore directory and the two pre-restore copies when you no longer need them.
