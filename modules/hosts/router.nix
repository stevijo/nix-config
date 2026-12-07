# The router: a small machine which routes between the local network and
# the Fritzbox, and terminates the IPsec tunnel to it.
#
# The host specific settings live in `modules/hosts/router/`.
{ config, ... }:

let
  inherit (config.nixos.modules) docker sops server;

  stateVersion = "22.11";
in
{
  config = {
    nixos.configurations.router = {
      sshTarget = "stevijo@router";
      buildOnTarget = true;
      tags = [ "network" ];

      module = { config, ... }: {
        username = "stevijo";

        imports = [
          docker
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
