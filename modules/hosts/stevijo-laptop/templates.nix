# The WireGuard interface of the laptop reads its secrets from sops, so it has
# to wait for them.
#
# This is an extension of the host, so it gets `prev` bound to the laptop
# without it.
{ ... }:

{
  nixos.configurations.stevijo-laptop.extensions = { config, lib, prev, pkgs, ... }: {
    systemd.services = {
      "wg-quick-wg0" = {
        after = [ "sops-install-secrets.service" ];
        requires = [ "sops-install-secrets.service" ];
      };
    };
    nix.extraOptions = ''
      !include ${config.sops.templates."access-tokens.conf".path}
    '';

    sops.templates."access-tokens.conf" = {
      content = ''
        access-tokens = github.com=${config.sops.placeholder.github}
      '';
      mode = "0644";
    };
  };
}
