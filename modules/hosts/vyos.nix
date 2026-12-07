# The faster-router: the router at the edge of the network.
#
# It routes between the internet, the server network and the tunnels of the
# home network, and it terminates the IPsec tunnel to the bigbox.
#
# The host specific settings live in `modules/hosts/vyos/`.
#
# The machine which runs it is the one of the remote Proxmox which is on the
# network of the office.
{ config, inputs, ... }:

let
  inherit (config.nixos.modules) firewall sops tunnel vpp server;

  stateVersion = "26.05";
in
{
  config = {
    nixos.configurations.vyos = {
      sshTarget = "stevijo@vyos:2222";
      buildOnTarget = false;
      tags = [ "network" ];

      module = { config, lib, ... }: {
        username = "stevijo";

        imports = [
          firewall
          sops
          tunnel
          server
          vpp
          ./vyos/_hardware-configuration.nix
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
