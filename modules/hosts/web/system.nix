# The system settings of the host: its name, its user, the way it is
# reached over SSH and the packages it needs.
{ ... }:

{
  nixos.configurations.web.module = { config, lib, pkgs, ... }: {
    # The name of the machine is kept, because the archives of the backups
    # are named after it.
    networking.hostName = "web";

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    time.timeZone = "Europe/Prague";

    i18n.defaultLocale = "en_US.UTF-8";

    services.openssh = {
      enable = true;

      settings = {
        PasswordAuthentication = false;
        LoginGraceTime = 10;
        MaxStartups = "30:30:100";
      };
    };

    users.users.stevijo = {
      isNormalUser = true;
      group = "wheel";
      extraGroups = [
        "network"
        "docker"
      ];
    };

    security.sudo.extraRules = [
      {
        users = [ "stevijo" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];

    environment.systemPackages = with pkgs; [
      git
      vim
      borgbackup
    ];

    services.fstrim.enable = true;

    system.stateVersion = "26.11";
  };
}
