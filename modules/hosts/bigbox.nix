# The bigbox: the router of the home network.
#
# It routes between the local networks and the internet, serves the
# addresses of the local networks, and terminates the IPsec tunnel to the
# faster-router.
#
# The host specific settings live in `modules/hosts/bigbox/`.
{ config, inputs, ... }:

let
  inherit (config.nixos.modules) firewall sops tunnel vpp server;

  stateVersion = "26.05";
in
{
  config = {
    nixos.configurations.bigbox = {
      homeManager = inputs.home-manager;
      sshTarget = "stevijo@192.168.178.1";
      buildOnTarget = false;
      tags = [ "network" ];

      module = { config, lib, ... }: {
        username = "stevijo";

        imports = [
          firewall
          sops
          tunnel
          vpp
          server
          ./bigbox/_hardware-configuration.nix
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
