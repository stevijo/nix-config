{ ... }:

{
  nixos.configurations.k3s-node-1.module = { config, pkgs, lib, ... }: {
    services.k3s = {
      enable = true;
      tokenFile = config.sops.secrets.agent-token.path;
      role = "agent";
      serverAddr = "https://192.168.178.20:6443";
      nodeIP = "192.168.178.21,${config.sops.placeholder."node-ip"}";
      extraKubeletConfig = {
        imageGCHighThresholdPercent = 40;
        imageGCLowThresholdPercent = 35;
        failSwapOn = false;
      };
    };

    systemd.services.stop-k3s =
      let
        networkTargets = lib.optionals (!config.networking.useNetworkd) (
          map (name: "network-addresses-${name}.service")
            (lib.attrNames config.networking.interfaces)
        );

      in
      {
        description = "Kill k3s";
        wantedBy = [ "multi-user.target" ];
        requiredBy = [ "k3s.service" ];
        after = networkTargets ++ [
          "iscsi.service"
          "iscsid.service"
          "remote-fs.target"
        ];
        requires = networkTargets ++ [
          "iscsi.service"
          "iscsid.service"
          "remote-fs.target"
        ];
        before = [ "k3s.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${pkgs.coreutils}/bin/true";
          ExecStop = "${pkgs.k3s}/bin/k3s-killall.sh";
        };
      };

    systemd.services.k3s = {
      path = [
        pkgs.openiscsi
      ];
    };

    networking.firewall.enable = false;

    boot.supportedFilesystems = [ "nfs" ];
    services.rpcbind.enable = true;
    environment.systemPackages = [
      pkgs.nfs-utils
    ];
    services.openiscsi = {
      enable = true;
      name = "iqn.1993-08.org.debian:01:a4b5157f8afe";
      enableAutoLoginOut = true;
      discoverPortal = "192.168.179.1:3260";
    };
  };
}
