{ ... }:

{
  nixos.configurations.vyos.module = { lib, pkgs, ... }: {
    systemd.network.netdevs = {
      "10-conn1" = {
        netdevConfig = {
          Name = "conn1";
          Kind = "vrf";
        };
        vrfConfig.Table = 100;
      };

      "10-conn2" = {
        netdevConfig = {
          Name = "conn2";
          Kind = "vrf";
        };
        vrfConfig.Table = 101;
      };
    };

    systemd.network.networks = {
      "10-conn1" = {
        matchConfig.Name = "conn1";
      };
      "10-conn2" = {
        matchConfig.Name = "conn2";
      };
    };
  };
}
