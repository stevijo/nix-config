{ ... }:

{
  nixos.configurations.vyos.module = { config, lib, ... }: {

    systemd.services.strongswan-swanctl = {
      after = [ "vpp.service" ];
      wants = [ "vpp.service" ];

      # The associations of the IPsec live in the processor of the packets,
      # which only learns them from the events of the kernel when they are
      # made: a restart of the processor loses them, and the tunnels are
      # silent until they are made again. The service is therefore restarted
      # with the processor.
      partOf = [ "vpp.service" ];
    };
    services.strongswan-swanctl = {
      enable = true;

      swanctl = {
        connections = {
          vpp-lab = {
            version = 2;

            proposals = [ "chacha20poly1305-sha256-curve25519-ke1_mlkem768" ];

            local_addrs = [ "${config.sops.placeholder."public-ipv4"}" ];
            remote_addrs = [ "%any" ];
            dpd_timeout = "120";
            dpd_delay = "30";

            mobike = false;
            encap = true;

            local.main = {
              id = "vpp-lab";
              auth = "psk";
            };

            remote.main = {
              id = "vyos-lab";
              auth = "psk";
            };

          };
        };

        secrets.ike = {
          "ike-vpp-lab" = {
            id."vyos-lab" = "vyos-lab";
            id."vpp-lab" = "vpp-lab";
            secret = "\"${config.sops.placeholder."ipsec-psk"}\"";
          };
        };
      };
    };
  };
}
