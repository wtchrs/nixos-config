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
Before reinstalling, [test a recent R2 snapshot](RECOVERY.md#test-a-snapshot) with the original Restic password.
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

Run `systemctl stop restic-backups-services-r2.timer` before installing credentials.
Wait for any running backup to finish.
Create these root-owned files with mode `0600`.

| File | Contents |
| --- | --- |
| `/var/lib/acme-secrets/cloudflare.env` | `CF_DNS_API_TOKEN` with [DNS edit and zone read access](https://go-acme.github.io/lego/dns/cloudflare/) for `wtchrs.xyz` |
| `/etc/restic/r2.env` | Repository URL and R2 credentials from the template in [restic.nix](services/restic.nix) |
| `/etc/restic/srv-cloud-2.password` | One line with the repository password |

Run `systemctl restart acme-order-renew-services.service` to request the certificate.
**If restoring a snapshot, skip account creation and follow the [recovery guide](RECOVERY.md).**

For a new installation, start Caddy with `systemctl restart caddy`.
Create the [Forgejo administrator](https://forgejo.org/docs/latest/admin/command-line/) as the `forgejo` user.

```bash
sudo -u forgejo forgejo admin user create --work-path /var/lib/forgejo \
  --username ADMIN_NAME --email ADMIN_EMAIL --admin --random-password
```

Temporarily enable `openRegistration` in [atuin-server.nix](services/atuin-server.nix) and deploy.
Run `atuin register` on a configured client. Disable registration and deploy again.

## Backups

On a new installation, verify the R2 bucket and prefix before creating a repository.
Run `restic-services-r2 init` **only for a new, empty repository**.
For an existing repository, verify access with `restic-services-r2 snapshots`.
Leave the timer stopped during [recovery](RECOVERY.md).

Run the first backup in a maintenance window. It briefly stops an active Forgejo instance.
The job checks repository access, the Atuin dump and available staging space first.
It restarts Forgejo after the copy, before validating and uploading the staged files.
An inactive instance stays inactive.

```bash
systemctl start restic-backups-services-r2.service
cat /var/lib/backup-health/backup.json
restic-services-r2 snapshots --host srv-cloud-2 --tag services --latest 1
```

After the first successful backup, run `systemctl start restic-backups-services-r2.timer`.
The timer runs daily between 04:00 and 04:15 server time.
The status file records UTC timestamps. `lastSuccess` advances only after backup, retention, and the Restic check succeed.
Investigate `failed`, a stale `running` status, or a missing daily success.
Check Forgejo first if the job failed during the copy.

```bash
systemctl status forgejo.service restic-backups-services-r2.timer
journalctl -u restic-backups-services-r2.service -u postgresqlBackup-atuin.service -u forgejo.service --since yesterday
```
