{
  config,
  lib,
  pkgs,
  ...
}:

let
  backup = config.services.restic.backups.services-r2;
  stage = "/var/backup/restic-stage/forgejo";
  dump = "${config.services.postgresqlBackup.location}/atuin.sql.gz";
  hook = "${pkgs.runtimeShell} ${./backup.sh}";
in
{
  services.postgresqlBackup = {
    enable = true;
    databases = [ "atuin" ];

    # Run the dump from the restic preparation step.
    startAt = [ ];
  };

  services.restic.backups.services-r2 = {
    # Create `/etc/restic/r2.env`:
    #   RESTIC_REPOSITORY=s3:https://<account-id>.r2.cloudflarestorage.com/<bucket>/srv-cloud-2
    #   AWS_ACCESS_KEY_ID=<R2-access-key-id>
    #   AWS_SECRET_ACCESS_KEY=<R2-secret-access-key>
    #   AWS_DEFAULT_REGION=auto
    environmentFile = "/etc/restic/r2.env";

    # Write your one-line restic repository password
    # in `/etc/restic/srv-cloud-2.password`
    passwordFile = "/etc/restic/srv-cloud-2.password";

    # Provision the repository explicitly. A bad URL must fail before downtime.
    initialize = false;

    paths = [
      stage
      dump
    ];

    extraBackupArgs = [
      "--host srv-cloud-2"
      "--tag services"
    ];

    timerConfig = {
      OnCalendar = "*-*-* 04:00:00";
      RandomizedDelaySec = "15m";
      Persistent = true;
    };

    pruneOpts = [
      "--keep-daily 7"
      "--keep-weekly 4"
      "--keep-monthly 12"
    ];

    runCheck = true;
  };

  systemd.services.restic-backups-services-r2 = {
    path = [
      backup.package
      pkgs.coreutils
      pkgs.gzip
      pkgs.jq
      pkgs.rsync
      pkgs.sqlite
      pkgs.systemd
    ];

    serviceConfig = {
      # Let the hooks report missing credentials even if the file is absent.
      EnvironmentFile = lib.mkForce "-${backup.environmentFile}";
      StateDirectory = "backup-health";
      StateDirectoryMode = "0700";
      UMask = "0077";
      TimeoutStartSec = "6h";
      TimeoutStopSec = "3min";
    };

    preStart = lib.mkBefore ''
      ${hook} prepare ${
        lib.escapeShellArgs [
          config.services.forgejo.stateDir
          stage
          dump
        ]
      }
    '';
    # The oneshot reaches ExecStartPost only after backup, prune and check.
    postStart = ''touch "$RUNTIME_DIRECTORY/completed"'';
    postStop = lib.mkBefore ''
      ${hook} finish
    '';
  };
}
