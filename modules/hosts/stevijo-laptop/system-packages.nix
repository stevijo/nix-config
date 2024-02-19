{ ... }:

{
  nixos.configurations.stevijo-laptop.module = { lib, pkgs, ... }: {

    environment.systemPackages =
      with pkgs; [
        git
        restic
        nautilus
        lm_sensors
        acpi
        imagemagick
        nodejs_24
        python3
        gnome-control-center
        gnome-tweaks
        google-chrome
        alsa-utils
        sysstat
        firefox
        rclone
        tpm2-tss
        sbctl
        texmaker
        texliveFull
        prismlauncher
        gcc
        age-plugin-yubi25519
        age-plugin-secp384
        age-plugin-yubikey
        age
        yubikey-manager
        yubioath-flutter
        pinentry-curses
        android-tools
      ];
  };
}
