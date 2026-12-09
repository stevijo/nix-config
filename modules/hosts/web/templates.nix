{ ... }:

{
  nixos.configurations.web.extensions = { config, lib, prev, pkgs, ... }:
    let
      networks = lib.filterAttrs (name: _: lib.hasPrefix "network-addresses-" name) prev.config.systemd.services;
      serviceNames = lib.attrNames networks;
    in
    {
      systemd.services = lib.genAttrs serviceNames (name: {
        after = [ "sops-install-secrets.service" ];
        requires = [ "sops-install-secrets.service" ];
        serviceConfig.ExecStart = lib.mkForce "${pkgs.bash}/bin/bash ${config.sops.templates.${name}.path}";
      });

      sops.templates = lib.mapAttrs
        (name: value: {
          file = "${pkgs.writeShellApplication {
            name = "setup-addresses";
            text = value.script;
          }}/bin/setup-addresses";
          mode = "0500";
        })
        networks;
    };
}
