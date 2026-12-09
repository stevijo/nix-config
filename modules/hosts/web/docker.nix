# Docker, which runs the containers of the compose files.
#
# The compose files are not part of this repository, they live in the home
# of the user and they are used as they are.
{ ... }: {
  nixos.configurations.web.module = { pkgs, ... }: {
    virtualisation.docker = {
      enable = true;
    };

    # docker already does use firewall
    networking.firewall.enable = false;
  };
}
