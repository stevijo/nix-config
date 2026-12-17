{ ... }:

{
  nixos.configurations.vyos.module = { config, lib, pkgs, ... }: {
    systemd.services.vpp.serviceConfig.Type = lib.mkForce "notify";

    services.vpp = {
      enable = lib.mkForce true;

      hugepages = {
        enable = true;
        count = lib.mkForce 2560;
      };

      settings = {
        unix = {
          log = "/var/log/vpp.log";
          full-coredump = true;

          "systemd-notify" = true;
        };

        cpu = {
          main-core = lib.mkForce 2;
          corelist-workers = lib.mkForce "3-7";
        };

        buffers = {
          "buffers-per-numa" = 212480;
          page-size = "2M";
        };

        plugins.plugin = {
          default.disable = true;
          "avf_plugin.so".enable = true;
          "acl_plugin.so".enable = true;
          "dpdk_plugin.so".enable = true;
          "gre_plugin.so".enable = true;
          "lacp_plugin.so".enable = true;
          "linux_cp_plugin.so".enable = true;
          "linux_nl_plugin.so".enable = true;
          "nat_plugin.so".enable = true;
          "l3xc_plugin.so".enable = true;
          "tunnel_group_plugin.so".enable = true;
          "dns_plugin.so".enable = true;
          "crypto_sw_scheduler_plugin.so".enable = true;
          "ip_session_redirect_plugin.so".enable = true;
          "vmxnet3_plugin.so".enable = true;
          "dispatch_trace_plugin.so".enable = true;
        };

        crypto-engines = {
          default.disable = true;
          native.enable = true;
          ipsecmb.enable = true;
          openssl.enable = true;
        };

        "linux-cp" = {
          lcp-sync = true;
          lcp-auto-subint = true;
        };

        "linux-xfrm-nl" = {
          nl-rx-buffer-size = 268435256;
        };

        "linux-nl" = {
          nl-rx-buffer-size = 268435456;
        };

        statseg = {
          size = lib.mkForce "128M";
          page-size = lib.mkForce "2M";
        };

        memory = {
          main-heap-size = lib.mkForce "4G";
          main-heap-page-size = lib.mkForce "2M";
          default-hugepage-size = lib.mkForce "2M";
        };

        dpdk = {
          dev."0000:01:00.0" = {
            name = "eth1";
            num-rx-desc = 4096;
            num-tx-desc = 4096;
            num-rx-queues = 5;
            num-tx-queues = 5;

            rss = {
              ipv4 = true;
              ipv4-tcp = true;
              ipv4-udp = true;
              esp = true;
            };
          };
        };
      };

      startupConfig = ''
        lcp lcp-sync on
        lcp lcp-auto-subint on

        lcp param route-no-paths on

        # The security associations of the IPsec are spread over the workers by
        # their index, so that the traffic of the tunnels is decrypted by
        # several workers and not by the one which received the first packet
        # of an association.
        set ipsec sa spread on

        lcp create eth1 host-if eth1
        set int mtu packet 1500 eth1
        set interface state eth1 up
      '';
    };

    systemd.services.vpp = {
      wantedBy = lib.mkForce [ "network-pre.target" ];
      before = lib.mkForce [ "network-pre.target" ];
      after = lib.mkForce [
        "syslog.target"
        "auditd.service"
      ];

    };
  };
}
