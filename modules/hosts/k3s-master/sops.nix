{ ... }: {
  nixos.configurations.k3s-master.module = { config, lib, ... }: {
    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.cluster-cidr = { };
    sops.secrets.service-cidr = { };
    sops.secrets.node-ip = { };

    sops.placeholder = lib.mkForce (lib.mapAttrs
      (
        name: _: "${builtins.hashString "sha256" name}:PLACEHOLDER"
      )
      config.sops.secrets);
  };
}
