# The ASUS ROG Xbox Ally X20.
#
# It runs nixos-unstable, because the Jovian vendor packages are compiled
# against a specific nixpkgs revision.
#
# The host specific settings live in `modules/hosts/ally/`.
{ config, inputs, ... }:

let
  inherit (config.nixos.modules) jovian sops server;

  stateVersion = "26.05";
in
{
  config = {
    nixos.configurations.ally = {
      nixpkgs = inputs.nixpkgs-unstable;
      homeManager = inputs.home-manager-unstable;
      sshTarget = "stevijo@ally";
      buildOnTarget = false;
      tags = [ "gaming" ];

      module = { config, ... }: {
        username = "stevijo";

        imports = [
          jovian
          sops
          server
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
