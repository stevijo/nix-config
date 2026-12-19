# The secrets of the router.
{ ... }:

{
  nixos.configurations.router.module = { ... }: {
    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.ikev-fritz = { };
    sops.secrets.remote-fritz = { };
    sops.secrets.remote-local = { };
    sops.secrets.github = { };
  };
}
