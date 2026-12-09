# The network of the machine: the addresses of its interface and the way
# to the internet.
{ ... }:

{
  nixos.configurations.web.module = { config, ... }: {
    networking.useDHCP = false;

    networking.nameservers = [ "1.1.1.1" ];

    networking.defaultGateway = "10.32.32.2";

    networking.defaultGateway6 = {
      address = "fe80::be24:11ff:fe11:3a99";
      interface = "ens18";
    };

    networking.interfaces.ens18 = {
      ipv4.addresses = [
        {
          address = "10.32.32.1";
          prefixLength = 24;
        }
        {
          address = "10.50.50.3";
          prefixLength = 24;
        }
      ];

      ipv6.addresses = [
        {
          address = config.sops.placeholder.ip-address;
          prefixLength = 128;
        }
      ];
    };
  };
}
