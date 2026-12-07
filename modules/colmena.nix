# The colmena hive, which deploys the remote hosts.
#
# Colmena evaluates the hosts itself, so the hive is built from the modules
# of the hosts: the same modules the NixOS configurations of the flake are
# built from. The extension of a host is applied to the system without it,
# which is the `prev` of the extension.
#
# The SSH target of a host is split into the host, the user and the port,
# which are the options of colmena.
{ config, lib, inputs, self, ... }:

let
  # "stevijo@vyos:2222" -> { user = "stevijo"; host = "vyos"; port = 2222; }
  parseSshTarget = target:
    let
      userAndHost = lib.splitString "@" target;
      user = if lib.length userAndHost > 1 then lib.head userAndHost else null;
      hostAndPort = lib.splitString ":"
        (if user == null then lib.head userAndHost else lib.last userAndHost);
      port =
        if lib.length hostAndPort > 1
        then builtins.fromJSON (lib.elemAt hostAndPort 1)
        else null;
    in
    {
      inherit user port;
      host = lib.head hostAndPort;
    };

  # The hosts which are deployed: the ones with an SSH target over SSH, the
  # others on the machine they run on.
  deployable = config.nixos.configurations;

  # The platform of the hive.
  defaultPlatform = "x86_64-linux";

  # The nixpkgs of a host, for the hive: the nixpkgs of the flake, imported
  # for the platform of the host, like the overlays do it. Colmena wants an
  # initialized nixpkgs attribute set, not a flake input.
  #
  # The library of the flake is used, because it knows the version of the
  # nixpkgs, which the version of the system is built from.
  initializedNixpkgs = source: platform:
    (import source { system = platform; }) // { lib = source.lib; };

  # The nixpkgs of the hive, and the ones of the hosts which pin another
  # revision.
  hiveNixpkgs = initializedNixpkgs inputs.nixpkgs defaultPlatform;

  nodeNixpkgs = lib.mapAttrs
    (name: host:
      let
        source = if host.nixpkgs == null then inputs.nixpkgs else host.nixpkgs;
      in
      if source.outPath == inputs.nixpkgs.outPath && host.platform == defaultPlatform
      then null
      else initializedNixpkgs source host.platform)
    deployable;

  # The node of a host: the modules of the host, and where to deploy it.
  nodeOf = name: host:
    let
      # A host without an SSH target is deployed on the machine it runs on.
      ssh = if host.sshTarget == null then null else parseSshTarget host.sshTarget;
    in
    { ... }: {
      imports =
        config.nixos.hostModules.${name}
        ++ lib.optional (host.extensions != null) host.extensions;

      # The extension of the host is applied to the system without it.
      _module.args.prev = config.nixos.hostBase.${name};

      # The nixpkgs of the host, so that `<nixpkgs>` points to it.
      nixpkgs.flake.source =
        (if host.nixpkgs == null then inputs.nixpkgs else host.nixpkgs).outPath;

      deployment = {
        inherit (host) buildOnTarget tags;
        targetHost = if ssh == null then null else ssh.host;
        targetUser = if ssh == null then null else ssh.user;
        targetPort = if ssh == null then null else ssh.port;
        allowLocalDeployment = ssh == null;
      };
    };
in
{
  flake.colmenaHive = inputs.colmena.lib.makeHive (
    {
      meta = {
        nixpkgs = hiveNixpkgs;
        specialArgs = { inherit inputs; };
        machinesFile = self.nixosConfigurations.stevijo-laptop.config.environment.etc."nix/machines".source;
      } // lib.optionalAttrs (nodeNixpkgs != { }) {
        nodeNixpkgs = lib.filterAttrs (_: nixpkgs: nixpkgs != null) nodeNixpkgs;
      };
    }
    // lib.mapAttrs nodeOf deployable
  );

  perSystem = { pkgs, system, ... }: {
    packages.colmena = inputs.colmena.packages.${system}.colmena;

    # The home-manager configurations of the hosts which are not NixOS are
    # activated by hand.
    packages.home-manager = inputs.home-manager.packages.${system}.home-manager;
  } // lib.optionalAttrs (lib.hasSuffix "-darwin" system) {
    # The macOS hosts are not NixOS, so colmena cannot deploy them either.
    packages.darwin-rebuild = inputs.nix-darwin.packages.${system}.darwin-rebuild;
  };
}
