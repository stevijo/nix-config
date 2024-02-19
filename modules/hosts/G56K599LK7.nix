# The macOS host.
#
# The host specific settings live in `modules/hosts/G56K599LK7/`.
{ ... }:

let
  stateVersion = "22.11";
in
{
  config = {
    nixDarwin.configurations.G56K599LK7 = {
      platform = "aarch64-darwin";
      module = { config, ... }: {
        username = "stefan.mayer";

        nixpkgs.hostPlatform = "aarch64-darwin";
        networking.hostName = "G56K599LK7";
        system.stateVersion = 6;

        home-manager.users.${config.username} = {
          home.stateVersion = stateVersion;
        };
      };
    };
  };
}
