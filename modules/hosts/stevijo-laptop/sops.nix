{ ... }:

{
  nixos.configurations.stevijo-laptop.module = { config, lib, ... }: {

    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.hosts-file = {
      mode = "0444";
    };
    sops.secrets.wg0 = { };
    sops.secrets.prefix = { };
    sops.secrets.github = { };

    environment.etc.hosts.source = lib.mkForce config.sops.secrets.hosts-file.path;
  };
}
