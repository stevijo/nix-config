# The backup of the data of the machine, which is sent to the borg server
# every night.
#
# The script of the backup is in the store, so that it has the interpreter
# of the nix store, and the timer of the systemd runs it.
{ ... }: {
  nixos.configurations.web.module = { config, lib, pkgs, ... }:
    let
      # The script of the backup.
      backup = pkgs.writeShellApplication {
        name = "borg-backup";

        runtimeInputs = [
          pkgs.borgbackup
          pkgs.docker
          pkgs.openssh
        ];

        text = ''
          # The dumps of the databases of the containers, which are backed up
          # with the data of the machine.
          docker exec web-db-1 pg_dump -U postgres teamspeak > /var/backups/teamspeak.sql
          docker exec web-db-1 pg_dump -U postgres jeunesse > /var/backups/jeunesse.sql
          docker exec web-mysql-db-1 mysqldump -u root --password="$(cat /run/secrets/mysql-root-password)" johanna > /var/backups/johanna.sql
          docker exec web-mysql-db-1 mysqldump -u root --password="$(cat /run/secrets/mysql-root-password)" lostlara > /var/backups/lostlara.sql

          # The repository of the backups, which is on the borg server.
          REPOSITORY=ssh://borg@192.168.178.20:2222/var/backups/borg/yoforaride.com/backup

          # The key of the machine on the borg server.
          export BORG_UNKNOWN_UNENCRYPTED_REPO_ACCESS_IS_OK=yes
          export BORG_RSH="ssh -i /run/secrets/borg-ssh-key -o IdentitiesOnly=yes"

          borg create -v --stats \
              "$REPOSITORY::jnstestimonials-{now:%Y-%m-%d}" \
              /home/stevijo/compose-files \
              /opt/docker \
              /var/backups/*.sql \
              --exclude /opt/docker/csgo

          # The archives of this machine are the ones which start with its
          # name, so that the archives of the other machines are kept.
          borg prune -v --list "$REPOSITORY" --prefix '{hostname}-' \
              --keep-daily=7 --keep-weekly=4 --keep-monthly=6

          borg compact "$REPOSITORY"
        '';
      };
    in
    {
      # The host key of the borg server, which the backup checks.
      programs.ssh.knownHosts."borg-server-ed25519" = {
        hostNames = [ "[192.168.178.20]:2222" ];
        publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAl7Jnv2OHsz1spq9HlSa4DYFUtELbnFxcJBgUODVVWj";
      };

      programs.ssh.knownHosts."borg-server-ecdsa" = {
        hostNames = [ "[192.168.178.20]:2222" ];
        publicKey = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBDcWgoSEAxAQTyvTFMQzFvBREj5OcdBwB0JqKvU637OGMIOzLxBnjsAXBJWcqGmAhyz1m00DfYWLi7GJpft1uqQ=";
      };

      systemd.services.borg-backup = {
        description = "The backup of the data of the machine";

        # The secrets of the backup are written at every boot.
        after = [ "sops-install-secrets.service" ];
        requires = [ "sops-install-secrets.service" ];

        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${backup}/bin/borg-backup";
          User = "root";
        };
      };

      # The dumps of the databases are written here.
      systemd.tmpfiles.rules = [
        "d /var/backups 0755 root root - "
      ];

      systemd.timers.borg-backup = {
        description = "The nightly backup of the data of the machine";
        wantedBy = [ "timers.target" ];

        timerConfig = {
          OnCalendar = "*-*-* 02:50:00";

          # The backup is run after a downtime, which skipped it.
          Persistent = true;
        };
      };

      # The script can also be run by hand.
      environment.systemPackages = [ backup ];
    };
}
