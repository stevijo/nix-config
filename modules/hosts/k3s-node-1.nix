# The k3s node: the first agent of the Kubernetes cluster.
#
# It runs the k3s agent, which joins the server of the cluster and runs the
# workloads of its nodes. Its storage is attached over iSCSI.
#
# The host specific settings live in `modules/hosts/k3s-node-1/`.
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
    nixos.configurations.k3s-node-1 = {
      sshTarget = "stevijo@192.168.178.21";
      buildOnTarget = false;
      tags = [ "kubernetes" ];

      module = { config, lib, ... }: {
        username = "stevijo";

        imports = [
          sops
          server
          ./k3s-node-1/_hardware-configuration.nix
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
