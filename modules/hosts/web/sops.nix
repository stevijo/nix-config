# The secrets of the host, which are written by a service at every boot.
{ ... }: {
  nixos.configurations.web.module = { config, lib, ... }: {
    sops.defaultSopsFile = ./secrets.yaml;
    sops.age.keyFile = "/home/stevijo/.config/sops/age/keys.txt";

    # The key of the machine on the borg server.
    sops.secrets."borg-ssh-key" = { };

    # The password of the root of the database of the websites.
    sops.secrets."mysql-root-password" = { };
    sops.secrets.ip-address = { };
  };
}
