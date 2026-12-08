# The nixpkgs overlays of this configuration.
#
# They pull in the packages of nixos-unstable, patch the SteamOS manager for
# the Ally, and add the age plugin for the YubiKey.
#
# The overlay is exported as `overlays.default` (which every configuration
# applies via `base.nix`), and the packages it defines are exported as
# `packages.<system>.*`, so they can be installed with `nix profile`.
{ inputs, lib, config, ... }:

let
  overlay = final: prev:
    let
      system = prev.stdenv.hostPlatform.system;
      age' = prev.age;
      unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    rec {
      inherit (unstable)
        kitty
        neovim-unwrapped
        sway-unwrapped
        wlroots
        yubico-piv-tool
        nerd-fonts;
      direnv = prev.direnv.overrideAttrs (_: {
        doCheck = false;
      });
      age-plugin-yubi25519 = final.callPackage ./packages/age-plugin-yubi25519.pkg.nix { };
      age-plugin-secp384 = final.callPackage ./packages/age-plugin-secp384.pkg.nix { };
      colmena = inputs.colmena.packages.${system}.colmena;
      cosign =
        let
          version = "3.1.6";
        in
        prev.lib.warnIf (prev.lib.versionOlder version prev.cosign.version)
          "nixpkgs' cosign is ${prev.cosign.version} now: remove the cosign overlay"
          prev.cosign.overrideAttrs
          (attrs: {
            doCheck = false;
            patches = [
              (final.fetchpatch2 {
                name = "pkcs11.patch";
                url = "https://github.com/trukhinyuri/cosign/commit/157a9ed16318f5027886a1e0af18eba7e8d1a316.patch?full_index=1";
                hash = "sha256-of37Pd53GdNWti84rg54yRDNDYYAfbprmJOJMU8KlPk=";
              })
            ];
          });

      age-plugin-yubikey =
        let
          version = "0.6.0";
        in
        prev.lib.warnIf (prev.lib.versionAtLeast prev.age-plugin-yubikey.version version)
          "nixpkgs' age-plugin-yubikey is ${prev.age-plugin-yubikey.version} now: remove the age-plugin-yubikey overlay"
          prev.age-plugin-yubikey.overrideAttrs
          (attrs: {
            inherit version;

            src = final.fetchFromGitHub {
              owner = "str4d";
              repo = "age-plugin-yubikey";
              tag = "v${version}";
              hash = "sha256-BLiwOLXYR8cXV0RwB/mgGeYubAi3vwvvkHpnZz2FayY=";
            };

            cargoHash = "sha256-vtamtRysiB22GA40gaeScQiElH9+VZcSa97CjTodhHA=";
          });
      stevijoAge = age'.withPlugins (plugins: lib.attrsets.attrValues plugins ++ [
        age-plugin-yubi25519
        age-plugin-secp384
      ]);
    };
in
{
  flake.overlays.default = overlay;

  perSystem = { system, ... }:
    let
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = [ config.flake.overlays.default ];
        config.allowUnfree = true;
      };
    in
    {
      _module.args.pkgs = pkgs;

      legacyPackages = pkgs;
    };
}
