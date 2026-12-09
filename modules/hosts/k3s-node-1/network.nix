{ ... }: {
  nixos.configurations.k3s-node-1.module = { ... }: {

    networking.useDHCP = false;
    networking.defaultGateway = "192.168.178.1";

    boot.kernel.sysctl = {
      "net.ipv6.conf.all.accept_ra" = 2;
      "net.ipv6.conf.default.accept_ra" = 2;
    };

    networking.nameservers = [ "192.168.178.1" ];

    networking.hosts = {
      "192.168.178.21" = [ "registry.stevijo.me" ];
    };

    networking.vlans = {
      vlan2 = {
        id = 2;
        interface = "enp1s0";
      };
    };
    networking.interfaces = {
      vlan2 = {
        useDHCP = false;
        ipv4.addresses = [
          {
            address = "192.168.178.21";
            prefixLength = 24;
          }
        ];
      };
      enp1s0 = { };
      ens19 = {
        useDHCP = false;
        ipv4.addresses = [
          {
            address = "192.168.179.21";
            prefixLength = 24;
          }
        ];
      };
    };
  };
}
