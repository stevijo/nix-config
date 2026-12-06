# The WireGuard interface of the laptop reads its secrets from sops, so it has
# to wait for them.
#
# This is an extension of the host, so it gets `prev` bound to the laptop
# without it.
{ ... }:

{
  nixos.configurations.stevijo-laptop.extensions = { config, lib, prev, ... }: {
    systemd.services = {
      "wg-quick-wg0" = {
        after = [ "sops-install-secrets.service" ];
        requires = [ "sops-install-secrets.service" ];
      };
    };
  };
}
