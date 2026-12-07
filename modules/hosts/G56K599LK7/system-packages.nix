{ inputs, ... }:

{
  nixDarwin.configurations.G56K599LK7.module = { config, lib, pkgs, ... }: {
    nixpkgs.overlays = [
      (final: prev:
        {
          inherit (import inputs.nixpkgs-unstable {
            system = prev.stdenv.hostPlatform.system;
          }) mise;
        })
    ];

    environment.systemPackages = with pkgs; [
      awscli2
      azure-cli
      kitty
      rectangle
      age-plugin-yubi25519
      age-plugin-secp384
      age-plugin-yubikey
      age
      mise
      cosign
    ];

    fonts.packages = with pkgs; [
      nerd-fonts.droid-sans-mono
    ];

    home-manager.sharedModules = [
      ({ lib, pkgs, ... }: {
        programs.kitty.font.size = lib.mkForce 18;

        programs.zsh.initContent = lib.mkAfter ''
          eval "$(${pkgs.mise}/bin/mise activate zsh)"
        '';
      })
    ];
  };
}
