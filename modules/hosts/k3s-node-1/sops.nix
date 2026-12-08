{ ... }: {
  nixos.configurations.k3s-node-1.module = { ... }: {
    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.agent-token = { };
    sops.secrets.node-ip = { };
  };
}
