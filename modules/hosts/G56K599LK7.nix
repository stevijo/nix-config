# The macOS host.
#
# The host specific settings live in `modules/hosts/G56K599LK7/`.
{ inputs, ... }:

let
  stateVersion = "22.11";
in
{
  config = {
    nixDarwin.configurations.G56K599LK7 = {
      platform = "aarch64-darwin";
      module = { config, ... }: {
        imports = [
          inputs.determinate.darwinModules.default
        ];

        username = "stefan.mayer";

        determinateNix = {
          enable = true;
          distributedBuilds = true;
          buildMachines = [
            {
              hostName = "router";
              systems = [ "x86_64-linux" "i686-linux" ];
              maxJobs = 32;
              speedFactor = 8;
              sshUser = "stevijo";
              sshKey = "/Users/stefan.mayer/.ssh/id_rsa";
              supportedFeatures = [ "big-parallel" "kvm" "nixos-test" ];
            }
          ];
          registry = config.nix.registry // {
            nixpkgs.flake = inputs.nixpkgs;
          };
        };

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
