{ inputs, ... }:

{
  nixos.configurations.stevijo-laptop.module = { config, lib, pkgs, ... }:
    {

      imports =
        [
          # The firmware blobs of the Framework 13.
          inputs.nixos-hardware.nixosModules.framework-11th-gen-intel

          # Include the results of the hardware scan.
          ./_hardware-configuration.nix
        ];

      nix = {
        distributedBuilds = true;
        buildMachines = [
          {
            hostName = "router";
            systems = [ "x86_64-linux" "i686-linux" ];
            maxJobs = 32;
            speedFactor = 8;
            sshUser = "stevijo";
            sshKey = "/home/stevijo/.ssh/id_mldsa44_ed25519";
            supportedFeatures = [ "big-parallel" "kvm" "nixos-test" ];
          }
        ];

        settings = {
          builders-use-substitutes = true;
          trusted-users = [ "@wheel" ];
        };
      };

      # Bootloader.
      boot.loader.efi.canTouchEfiVariables = true;

      boot.kernelPackages = pkgs.linuxPackagesFor (pkgs.linuxKernel.kernels.linux_7_3);

      boot.initrd.luks.devices."luks-4c38fd07-7b33-403d-a17d-a1fd1467698d".device = "/dev/disk/by-uuid/4c38fd07-7b33-403d-a17d-a1fd1467698d";
      networking.hostName = "stevijo-laptop"; # Define your hostname.
      networking.hostId = "2f6bdf89";
      boot.resumeDevice = "/dev/disk/by-uuid/b30200b1-b70d-4832-979e-be2a51413369";
      services.fstrim.enable = true;

      networking.networkmanager.enable = true;

      time.timeZone = "Europe/Prague";

      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "de_DE.UTF-8";
        LC_IDENTIFICATION = "de_DE.UTF-8";
        LC_MEASUREMENT = "de_DE.UTF-8";
        LC_MONETARY = "de_DE.UTF-8";
        LC_NAME = "de_DE.UTF-8";
        LC_NUMERIC = "de_DE.UTF-8";
        LC_PAPER = "de_DE.UTF-8";
        LC_TELEPHONE = "de_DE.UTF-8";
        LC_TIME = "de_DE.UTF-8";
      };

      services.xserver.xkb = {
        layout = "de";
        variant = "";
      };

      console.keyMap = "de";

      users.users.stevijo = {
        isNormalUser = true;
        description = "Stefan Mayer";
        extraGroups = [ "networkmanager" "wheel" ];
        packages = with pkgs; [ ];
      };

      # Allow unfree packages
      nixpkgs.config.allowUnfree = true;


      networking.firewall.enable = false;

      system.stateVersion = "24.05"; # Did you read the comment?
    };
}
