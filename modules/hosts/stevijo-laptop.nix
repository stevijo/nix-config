# The Framework 13 laptop.
#
# The host specific settings live in `modules/hosts/stevijo-laptop/`.
{ config, inputs, ... }:

let
  nixos = config.nixos.modules;

  stateVersion = "22.11";
in
{
  config = {
    nixos.configurations.stevijo-laptop.module = { config, ... }: {
      username = "stevijo";

      imports = with nixos; [
        docker
        sops
        sway
      ];

      home-manager.users.${config.username} = {
        home.stateVersion = stateVersion;
      };
    };
  };
}
