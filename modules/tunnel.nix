# The tunnels of GRE between the two routers, and the routing over them.
#
# The tunnels are made in the processor of the packets, and their other end is
# one device of the kernel, which routes over it. Every tunnel has its own
# pair of addresses on the connection to the provider, so that the packets of
# every tunnel have addresses of their own on the wire, and the card of the
# provider sends them to different queues.
#
# The tunnels are the members of one group of the processor of the packets,
# and the device of the kernel is paired with the group instead of with a
# tunnel: the kernel -- and the routing daemon with it -- sees one link to
# the other side, and the processor of the packets hands every packet to
# another tunnel of the group, so the traffic is spread over them packet by
# packet. The tunnels themselves are not visible to the kernel.
{ ... }:

{
  nixos.modules.tunnel = { config, lib, pkgs, ... }:
    let
      cfg = config.tunnel;

      sides = {
        local = {
          outer = 2;
          inner = 1;
          linkLocal = "fe80::a074:a5ff:fea1:d5cc";
          remoteLinkLocal = "fe80::aab8:e0ff:fe04:5323";
        };

        remote = {
          outer = 3;
          inner = 2;
          linkLocal = "fe80::aab8:e0ff:fe04:5323";
          remoteLinkLocal = "fe80::a074:a5ff:fea1:d5cc";
        };
      };

      side = sides.${cfg.side};
      other = if cfg.side == "local" then sides.remote else sides.local;

      # The network of the tunnels of GRE. Every tunnel of the machine carries
      # it: the tunnels are the paths to the same other side, and the kernel
      # reaches the other side over the group of them.
      innerNetwork = "10.14.1";

      # The address of the machine on the network of the tunnels.
      inner = "${innerNetwork}.${toString side.inner}";

      # The link-local addresses of the link which the tunnels make. The
      # kernel does not make addresses of its own on the links, so they are
      # written down.
      linkLocal = side.linkLocal;
      remoteLinkLocal = side.remoteLinkLocal;

      # The name of the tunnel of GRE in the processor of the packets. It is
      # the place of the tunnel in the list, not the number of the tunnel:
      # the processor names the tunnels in the order in which they are made.
      gre = tunnel: "gre${toString tunnel.index}";

      tunnels = lib.map
        (n: {
          index = n;

          # The addresses of the tunnel on the connection to the provider.
          # They are the traffic selector of the IPsec and the addresses of
          # the packets of the tunnel on the wire.
          outer = "10.12.${toString (n + 1)}.${toString side.outer}";
          outerRemote = "10.12.${toString (n + 1)}.${toString other.outer}";
        })
        (lib.range 0 (cfg.count - 1));

      # The children of the tunnels for a connection, given its own config.
      tunnelChildren = connection: lib.listToAttrs (map
        (tunnel: {
          name = "tunnel-${toString tunnel.index}";
          value = {
            esp_proposals = [ (lib.head connection.proposals) ];
            life_time = "1800s";
            local_ts = [ "${tunnel.outer}/32" ];
            remote_ts = [ "${tunnel.outerRemote}/32" ];

            ipcomp = false;
            mode = "tunnel";
            start_action = "start";
            close_action = "start";
            replay_window = 2040;
            dpd_action = if cfg.side == "remote" then "restart" else "clear";
          };
        })
        tunnels);
    in
    {
      options =
        {
          # Extend every swanctl connection with the children of the tunnels. The set
          # of connection names never depends on tunnel.connectionName this way: the
          # name is compared only inside the value of each connection, lazily, so the
          # enum of tunnel.connectionName can list the connections without recursion.
          services.strongswan-swanctl.swanctl.connections = lib.mkOption {
            type = lib.types.attrsOf (lib.types.submodule ({ name, config, ... }: {
              config.children = lib.mkIf (name == cfg.connectionName) (tunnelChildren config);
            }));
          };

          tunnel =
            let
              tunnelType = lib.types.submodule {
                options = {
                  index = lib.mkOption {
                    type = lib.types.int;
                    description = ''
                      The number of the tunnel, which is the number of the tunnel of GRE
                      in the processor of the packets and the name of its child in the
                      connection of the IPsec.
                    '';
                  };

                  outer = lib.mkOption {
                    type = lib.types.str;
                    description = ''
                      The address of the tunnel on the connection to the provider. It is
                      the traffic selector of the IPsec and the address of the packets of
                      the tunnel on the wire.
                    '';
                  };

                  outerRemote = lib.mkOption {
                    type = lib.types.str;
                    description = ''
                      The address of the other end of the tunnel on the connection to the
                      provider.
                    '';
                  };
                };
              };
            in
            {
              count = lib.mkOption {
                type = lib.types.int;
                description = ''
                  The number of the tunnels of GRE of the machine. There is one tunnel
                  per worker of the processor of the packets which is used, so that the
                  traffic of the tunnels is spread over them: the group of the tunnels
                  sends every packet by another one of them.
                '';
              };

              side = lib.mkOption {
                type = lib.types.enum [ "local" "remote" ];
                description = ''
                  Which end of the link the machine is.

                  The `local` end holds the address of the provider and the other end is
                  behind it: the faster-router is the `local` end, and the bigbox of the
                  lab is the `remote` one. The addresses of the tunnels are the same on
                  both sides, with the addresses of each end exchanged.
                '';
              };

              connectionName = lib.mkOption {
                type = lib.types.enum (builtins.attrNames config.services.strongswan-swanctl.swanctl.connections);
                description = ''
                  Name of the swanctl connection which carries the tunnels. The module
                  adds the children of the tunnels to it.
                '';
              };

              device = lib.mkOption {
                type = lib.types.str;
                default = "vpptun0";
                description = ''
                  The name of the device of the kernel which is the pair of the group of
                  the tunnels. It is the one interface of the link in the kernel: the
                  routing, the OSPF and the rules of the firewall name it.
                '';
              };

              group = lib.mkOption {
                type = lib.types.str;
                default = "tg0";
                description = ''
                  The name of the interface of the group of the tunnels in the processor
                  of the packets. The device of the kernel is paired with it.
                '';
              };

              tunnels = lib.mkOption {
                type = lib.types.listOf tunnelType;
                default = [ ];
                description = ''
                  The tunnels of GRE of the machine. The module of the tunnels makes
                  them from the number of them and the side of the machine.
                '';
              };
            };
        };
      config =
        {
          tunnel = {
            inherit tunnels;
          };

          networking.useNetworkd = lib.mkDefault true;

          services.vpp.startupConfig = lib.mkAfter (
            lib.concatMapStrings
              (tunnel: ''
                create gre tunnel src ${tunnel.outer} dst ${tunnel.outerRemote}
                set int mtu packet 1414 ${gre tunnel}
                set interface state ${gre tunnel} up
              '')
              tunnels
            + ''
              create tunnel-group ${cfg.group} ${lib.concatMapStrings
                (tunnel: "member ${gre tunnel} ")
                tunnels}
              set int mtu packet 1414 ${cfg.group}
              set interface state ${cfg.group} up

              lcp create ${cfg.group} host-if ${cfg.device} tun
            ''
          );

          # The device of the kernel which is the pair of the group of the
          # tunnels. It has the address of the network of the tunnels and the
          # link-local address of the link which the tunnels make.
          systemd.network.networks = {
            "40-${cfg.device}" = {
              matchConfig.Name = cfg.device;
              address = [
                "${inner}/24"
                "${linkLocal}/128"
              ];
              networkConfig.IPv6LinkLocalAddressGenerationMode = "none";
            };
          };

          # The route to the link-local address of the other side, and the
          # adjacency of the OSPF and of the OSPFv3 on the link of the tunnels.
          # The cost is the same as it was on every link of them, so that the
          # paths over the provider have the same metric.
          services.frr.config = lib.mkAfter ''
            ipv6 route ${remoteLinkLocal}/128 ${cfg.device}
            interface ${cfg.device}
             ip ospf area 1.1.1.1
             ip ospf bfd
             ip ospf bfd profile wireguard
             ip ospf cost 1
             ip ospf dead-interval 40
             ipv6 ospf6 area 1.1.1.1
             ipv6 ospf6 bfd
             ipv6 ospf6 bfd profile wireguard
             ipv6 ospf6 cost 1
            exit
            !
          '';

          systemd.network.links = {
            "10-vyos-${cfg.device}" = {
              matchConfig.OriginalName = cfg.device;
              linkConfig.TransmitQueueLength = 4096;
            };
          };

          boot.kernel.sysctl = {
            "net.ipv6.conf.default.addr_gen_mode" = 1;
          };

          firewall.rules.mangle.ipv4.prerouting.rules = [
            {
              action = "";
              counter = false;
              raw = ''
                udp dport 3784 iifname "${cfg.device}" ip ttl < 255 ip ttl set 255 continue
              '';
              comment = "Keep the TTL of the BFD packets of the tunnel";
            }
          ];

          firewall.rules.mangle.ipv6.prerouting.rules = [
            {
              action = "";
              counter = false;
              raw = ''
                ip6 nexthdr ospfigp iifname "${cfg.device}" ip6 hoplimit set 1 continue
                ip6 nexthdr udp udp dport 3784 iifname "${cfg.device}" ip6 hoplimit set 255 continue
              '';
              comment = "Keep the hop limit of the packets of the tunnel";
            }
          ];
        };
    };
}
