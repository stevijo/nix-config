{ ... }:

{
  nixos.configurations.k3s-master.module = { pkgs, ... }: {
    networking.hostName = "k3s-master";

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    time.timeZone = "Europe/Prague";

    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "cs_CZ.UTF-8";
      LC_IDENTIFICATION = "cs_CZ.UTF-8";
      LC_MEASUREMENT = "cs_CZ.UTF-8";
      LC_MONETARY = "cs_CZ.UTF-8";
      LC_NAME = "cs_CZ.UTF-8";
      LC_NUMERIC = "cs_CZ.UTF-8";
      LC_PAPER = "cs_CZ.UTF-8";
      LC_TELEPHONE = "cs_CZ.UTF-8";
      LC_TIME = "cs_CZ.UTF-8";
    };

    services.xserver.xkb = {
      layout = "gb";
      variant = "";
    };

    console.keyMap = "uk";

    environment.systemPackages = with pkgs; [
      git
      vim
      age
    ];

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        Port = 2222;
      };
    };

    users.users.stevijo = {
      isNormalUser = true;
      group = "wheel";
      extraGroups = [ "network" ];
    };

    system.stateVersion = "26.11";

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
    services.fstrim.enable = true;
  };
}
