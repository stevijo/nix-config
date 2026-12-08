# The k3s master: the server of the Kubernetes cluster.
#
# It runs the k3s server, which serves the API of the cluster and the
# registry of its images.
#
# The host specific settings live in `modules/hosts/k3s-master/`.
#
# The machine which runs it is a virtual machine of the remote Proxmox, on
# the network of the bigbox.
{ config, ... }:

let
  inherit (config.nixos.modules) sops server;

  stateVersion = "26.05";
in
{
  config = {
    nixos.configurations.k3s-master = {
      sshTarget = "stevijo@192.168.178.20";
      buildOnTarget = false;
      tags = [ "kubernetes" ];

      module = { config, lib, ... }: {
        username = "stevijo";

        imports = [
          sops
          server
          ./k3s-master/_hardware-configuration.nix
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
