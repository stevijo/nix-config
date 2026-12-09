# The ubuntu host: the machine of the websites.
#
# It runs the containers of the compose files, which live in the home of
# the user and are not part of this repository, and it sends its data to
# the borg server every night.
#
# The host specific settings live in `modules/hosts/ubuntu/`.
{ config, ... }:

let
  inherit (config.nixos.modules) sops server;

  stateVersion = "26.05";
in
{
  config = {
    nixos.configurations.web = {
      sshTarget = "stevijo@web:2222";
      buildOnTarget = false;
      tags = [ "servers" ];

      module = { config, lib, ... }: {
        username = "stevijo";

        imports = [
          sops
          server
          ./web/_hardware-configuration.nix
        ];

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
