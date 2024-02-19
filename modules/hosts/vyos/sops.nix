{ ... }:

{
  nixos.configurations.vyos.module = { ... }: {
    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";
    sops.secrets.asn = { };
    sops.secrets.bgp-password = { };
    sops.secrets.gateway-ipv4 = { };
    sops.secrets.host-ipv6 = { };
    sops.secrets.ipsec-psk = { };
    sops.secrets.local-ipv6 = { };
    sops.secrets.peer-asn = { };
    sops.secrets.peer-ipv6 = { };
    sops.secrets.peer-range = { };
    sops.secrets.route-target = { };
    sops.secrets.prefix-ipv6 = { };
    sops.secrets.public-ipv4 = { };
    sops.secrets.public-ipv4-secondary = { };
    sops.secrets.public-ipv6 = { };
    sops.secrets.wg-endpoint = { };
    sops.secrets.wg0-private-key = { };
  };
}
