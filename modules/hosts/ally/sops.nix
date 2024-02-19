{ ... }:

{
  nixos.configurations.ally.module = { config, lib, ... }: {

    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.hosts-file = {
      mode = "0444";
    };

    environment.etc.hosts.source = lib.mkForce config.sops.secrets.hosts-file.path;
  };
}
