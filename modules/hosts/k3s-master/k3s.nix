{ ... }:

{
  nixos.configurations.k3s-master.module = { config, pkgs, ... }: {
    services.k3s = {
      enable = true;
      disable = [
        "traefik"
        "local-storage"
      ];
      extraFlags = [
        "--cluster-cidr 10.42.0.0/16,${config.sops.placeholder."cluster-cidr"}"
        "--service-cidr 10.43.0.0/16,${config.sops.placeholder."service-cidr"}"
      ];
      role = "server";
      nodeIP = "192.168.178.20,${config.sops.placeholder."node-ip"}";
    };

    networking.firewall.enable = false;

    boot.supportedFilesystems = [ "nfs" ];
    services.rpcbind.enable = true;
    environment.systemPackages = [
      pkgs.nfs-utils
    ];
  };
}
