# The NixOS configurations of this configuration.
#
# The features live in `nixos.modules`, the hosts in `nixos.configurations`.
# The hosts are built into the `nixosConfigurations` of the flake here, next
# to the options they are read from.
#
# The module of a host is self-contained: it imports the features it needs,
# so that the colmena hive can be built from it.
{ config, lib, inputs, ... }:

let
  # The nixpkgs a host is built with.
  nixpkgsOf = host: if host.nixpkgs == null then inputs.nixpkgs else host.nixpkgs;

  # The home-manager a host is built with.
  homeManagerOf = host: if host.homeManager == null then inputs.home-manager else host.homeManager;
in
{
  options.nixos = {
    modules = lib.mkOption {
      type = lib.types.attrsOf lib.types.deferredModule;
      default = { };
      description = "The NixOS features of this configuration, keyed by feature name.";
    };

    configurations = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule {
        options = {
          module = lib.mkOption {
            type = lib.types.deferredModule;
            description = "The NixOS system of the host.";
          };

          extensions = lib.mkOption {
            type = lib.types.nullOr lib.types.deferredModule;
            default = null;
            description = ''
              A module which is applied after the host, with `prev` bound to the
              host without it.
            '';
          };

          nixpkgs = lib.mkOption {
            type = lib.types.nullOr lib.types.attrs;
            default = null;
            description = ''
              The nixpkgs flake to build this host with. Defaults to the
              `nixpkgs` input.
            '';
          };

          sshTarget = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = "user@host used when deploying this host over SSH.";
          };

          platform = lib.mkOption {
            type = lib.types.str;
            default = "x86_64-linux";
            description = "The platform this host runs on.";
          };

          homeManager = lib.mkOption {
            type = lib.types.nullOr lib.types.attrs;
            default = null;
            description = ''
              The home-manager flake to use for this host. It has to match the
              nixpkgs of the host.
            '';
          };

          buildOnTarget = lib.mkOption {
            type = lib.types.bool;
            default = false;
            description = ''
              Whether the host is built on itself, instead of on the machine
              which deploys it.
            '';
          };

          tags = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
            description = ''
              The tags of the host, used to select a group of hosts for a
              deployment.
            '';
          };

        };
      });
      default = { };
      description = "The NixOS hosts of this configuration.";
    };

    hostModules = lib.mkOption {
      type = lib.types.attrsOf (lib.types.listOf lib.types.deferredModule);
      default = { };
      description = ''
        The NixOS modules of each host: the host itself, its home-manager and
        the features every host has. They are shared by the configurations of
        the flake and by the colmena hive.
      '';
    };

    hostBase = lib.mkOption {
      type = lib.types.attrsOf lib.types.attrs;
      default = { };
      description = ''
        The NixOS system of each host, without its extension. It is the `prev`
        the extension of the host is applied to.
      '';
    };
  };

  config = {
    # The modules of the hosts.
    nixos.hostModules = lib.mapAttrs
      (name: host:
        let
          nixpkgs = nixpkgsOf host;
        in
        (lib.optional (host.platform == "x86_64-linux") inputs.determinate.nixosModules.default) ++
        (lib.optionals (nixpkgs == inputs.nixpkgs-unstable)
          [

            inputs.chaotic.nixosModules.default
            {
              chaotic.nyx.overlay.flakeNixpkgs.config = {
                allowBroken = true;
                allowUnsupportedSystem = true;
                allowUnfree = true;
              };
            }
          ]) ++
        [
          host.module
          (homeManagerOf host).nixosModules.home-manager
          config.nixos.modules.base
        ])
      config.nixos.configurations;

    # The systems of the hosts, without their extension.
    nixos.hostBase = lib.mapAttrs
      (name: host:
        let
          nixpkgs = nixpkgsOf host;
        in
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = config.nixos.hostModules.${name};
        })
      config.nixos.configurations;

    flake.nixosConfigurations = lib.mapAttrs
      (name: host:
        let
          base = config.nixos.hostBase.${name};
        in
        if host.extensions == null then
          base
        else
          base.extendModules {
            modules = [ host.extensions ];
            specialArgs = { prev = base; };
          }
      )
      config.nixos.configurations;
  };
}
