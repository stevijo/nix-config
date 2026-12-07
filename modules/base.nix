{ config, inputs, lib, ... }:

let
  overlays = lib.attrValues config.flake.overlays;
  nixosBase = config.nixos.modules.base;
  homeManager = config.homeManager.modules;
  homeManagerBase = homeManager.base;
  linuxBase = config.homeManager.modules.linux;
  darwinBase = config.homeManager.modules.darwin;
in
{
  nixDarwin.modules.base = {
    imports = [
      nixosBase
      inputs.mac-app-util.darwinModules.default
    ];
  };

  homeManager.modules.base = { config, lib, pkgs, ... }: {
    home.homeDirectory = lib.mkDefault "/${
      if pkgs.stdenv.hostPlatform.isDarwin then "Users" else "home"
    }/${config.home.username}";


    news.display = "silent";
  };

  nixos.modules.base = { config, lib, pkgs, inputs, ... }: {
    options = {
      username = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "The name of the primary user of this system.";
      };
    };

    config = {
      nixpkgs = {
        config = {
          allowBroken = true;
          allowUnsupportedSystem = true;
          allowUnfree = true;
        };
        inherit overlays;
      };

      nix =
        let
          withRegistryFlakes = lib.foldlAttrs
            (val: name: value: {
              nixPath = val.nixPath ++ [ "${name}=${value}" ];
              registry = val.registry // {
                ${name}.flake = value;
              };
            })
            {
              nixPath = [
                "nixpkgs=${inputs.nixpkgs}"
              ];
              registry = { };
            };
        in
        withRegistryFlakes
          {
            unstable = inputs.nixpkgs-unstable;
            local = lib.cleanSourceWith {
              name = "local-flake";
              src = ./..;
            };
          } //
        {
          settings = {
            max-jobs = lib.mkDefault "auto";
            experimental-features = [ "nix-command" "flakes" ];
            # I don't have an Intel mac.
            extra-platforms = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin "aarch64-darwin x86_64-darwin";
            # Nullify the registry for purity.
            flake-registry = builtins.toFile "empty-flake-registry.json" ''{"flakes":[],"version":2}'';
            require-sigs = lib.mkForce false;
            trusted-users = [ (if pkgs.stdenv.hostPlatform.isDarwin then config.username else "@wheel") ];
            download-buffer-size = lib.mkDefault 524288000;
          };
        };

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "bak";
      };
      home-manager.sharedModules = [
        homeManagerBase
        (if pkgs.stdenv.hostPlatform.isDarwin
        then
          darwinBase
        else
          linuxBase)
      ];
    };
  };
}
