{ inputs, ... }:

{
  nixDarwin.configurations.G56K599LK7.module = { config, lib, pkgs, ... }: {
    nixpkgs.overlays = [
      (final: prev:
        let
          unstable = import inputs.nixpkgs-unstable {
            system = prev.stdenv.hostPlatform.system;
          };
        in
        {
          mise =
            let
              version = "2026.11.6";
            in
            prev.lib.warnIf (prev.lib.versionOlder version unstable.mise.version)
              "nixpkgs' mise is ${unstable.mise.version} now: remove the mise overlay"
              unstable.mise.overrideAttrs
              (oldAttrs: {
                doCheck = false;

                patches = (oldAttrs.patches or [ ]) ++ [
                  ./0001-fix-http-use-rustls-on-macOS-so-native-tls-builds-ca.patch
                  (final.fetchpatch2 {
                    name = "use-http-client.path";
                    url = "https://github.com/jdx/mise/commit/c6d1c9a1cd8ac7c8529e29a3fc260c0a632a6582.patch?full_index=1";
                    hash = "sha256-xoKZhzeH6mLqsOlcRQDhJJRxvl4fxbEkFG+kgtQaO60=";
                  })
                ];
              });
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
      openssh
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
