{ ... }:

{
  nixos.configurations.stevijo-laptop.module = { config, lib, pkgs, ... }: {

    networking.wireguard.enable = true;
    networking.wg-quick.interfaces =
      let publicKey = "3ToM7Pg2tvAalsORya45gR0TS2wHSo7E5Mx7om0QISE=";
      in {
        wg0 = {
          autostart = false;
          privateKeyFile = config.sops.secrets.wg0.path;
          mtu = 1340;
          address = [ "172.30.0.5/24" ];
          postUp = ''
            wg set wg0 peer ${publicKey} allowed-ips +$(cat ${config.sops.secrets.prefix.path})::/48
            ip -6 address add $(cat ${config.sops.secrets.prefix.path}):dead::5/64 dev wg0
            ip -6 r add $(cat ${config.sops.secrets.prefix.path})::/48 dev wg0
          '';
          dns = [ "192.168.178.1" ];
          peers = [
            {
              inherit publicKey;
              allowedIPs = [
                "192.168.178.0/24"
                "192.168.2.0/24"
                "10.72.36.0/24"
              ];
              endpoint = "router:51820";
              persistentKeepalive = 60;
            }
          ];
        };
      };
  };
}
