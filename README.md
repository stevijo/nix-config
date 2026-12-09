# nix-config

Personal NixOS, nix-darwin and home-manager configuration, written in the
[dendritic pattern](https://github.com/mightyiam/dendritic): every file below
`modules/` is a top-level (flake-parts) module of one shared configuration,
and the lower-level modules (NixOS, home-manager, nix-darwin) live in the
shared namespace, where they can be composed and reused.

```
flake.nix                 the entry point
justfile                  the commands of this repository
modules/                  the dendritic tree, every .nix file is a module
  nixos.nix               the NixOS namespace, builds the NixOS hosts
  nix-darwin.nix          the nix-darwin namespace, builds the macOS hosts
  home-manager.nix        the home-manager namespace and its integration
  base.nix                the settings shared by every configuration
  profiles.nix            the home-manager profiles of Linux and macOS
  sway/                   the sway desktop, system and user side
  shell/                  zsh, starship, direnv, k9s
  jovian.nix + jovian/    the Steam Deck experience of the Ally
  neovim.nix + neovim/    neovim and its lua configuration
  users/                  the home-manager settings of each user
  docker.nix, sops.nix, kitty.nix, fontconfig.nix
  firewall.nix            the nftables rulesets of the routers
  vpp.nix                 the module of VPP, which is not in nixpkgs yet, and
                          the overlay of its patched package
  hosts/                  the hosts and their settings
  lib/pkgs.nix            the package set of the per-system outputs
  colmena.nix             the hive which deploys the hosts
  packages.nix + packages/  the packages and their callPackage files
  scripts/               the check of the configurations of the routers
  devshell.nix, update.nix, formatter.nix, overlays.nix
```

## Loading the modules

The files are found with
[import-tree](https://github.com/denful/import-tree), which imports every
`.nix` file below `modules/` as a module of this configuration:

```nix
# flake.nix
imports = [
  ((import inputs.import-tree).filterNot (lib.hasSuffix ".pkg.nix") ./modules)
];
```

Two kinds of files are not modules of this configuration and are therefore
skipped: the callPackage files, which end in `.pkg.nix`, and the content of
the directories whose name starts with an underscore.

## The namespace of the lower-level modules

The lower-level modules are stored in options of this configuration, one
namespace per kind of configuration:

| option                       | holds                                            |
| ---------------------------- | ------------------------------------------------ |
| `nixos.modules`              | the NixOS features, keyed by feature name         |
| `nixos.configurations`       | the NixOS hosts                                   |
| `homeManager.modules`        | the home-manager features                         |
| `nixDarwin.modules`          | the nix-darwin features                           |
| `nixDarwin.configurations`   | the nix-darwin hosts                              |

The tree is organised by feature, not by kind of configuration. A feature is
written by the module which implements it, and that module sets every kind of
configuration the feature touches:

```nix
# modules/sway/sway.nix
{
  nixos.modules.sway = { ... }: {
    programs.sway.enable = true;
  };

  homeManager.modules.sway = { ... }: {
    wayland.windowManager.sway.enable = true;
  };
}
```

A feature can be written by more than one file, in which case the modules
are merged (`modules/sway/rofi.nix` adds to `homeManager.modules.sway`). The options are declared next to the features they hold, in
`modules/nixos.nix`, `modules/home-manager.nix` and `modules/nix-darwin.nix`,
which also build the configurations of the flake.

## The hosts

A host is written by the module of the same name in `modules/hosts/`, its
settings live in `modules/hosts/<name>/`:

```nix
# modules/hosts/router.nix
{
  nixos.configurations.router = {
    homeManager = inputs.home-manager;
    sshTarget = "stevijo@router";
    buildOnTarget = true;
    tags = [ "network" ];
    module = { config, ... }: {
      imports = [ docker sops server ];
    };
  };
}
```

Besides its `module`, a host carries the metadata which is needed to build
and to deploy it: the `platform` and the `nixpkgs` to build it with, the
`homeManager` to build it with, the `sshTarget` it is deployed to, the
`buildOnTarget` which says whether it is built on itself, and the `tags` which
select a group of hosts.

The `module` of a host holds its features. The base module and its
home-manager are added to it in `nixos.hostModules`, which is shared by the
configurations of the flake and by the colmena hive.

A host may also have an `extensions` module. It is applied after the host
itself and gets `prev` bound to the host without it, which is how the
templates of the secrets read the file they replace.

The home-manager configuration of a host is part of its system: home-manager
runs inside NixOS and nix-darwin, so activating a host activates the home
configuration of its users as well.

| host             | kind       | platform       | notes                                          |
| ---------------- | ---------- | -------------- | ---------------------------------------------- |
| `router`         | nixos      | x86_64-linux   | routes and terminates the IPsec tunnel         |
| `bigbox`         | nixos      | x86_64-linux   | the router of the home network                 |
| `ally`           | nixos      | x86_64-linux   | runs nixos-unstable, for the Jovian vendor packages |
| `stevijo-laptop` | nixos      | x86_64-linux   | the Framework 13                               |
| `G56K599LK7`     | nix-darwin | aarch64-darwin | the macOS machine                              |
| `vyos`           | nixos      | x86_64-linux   | the router in colocation handling ipv6         |
| `k3s-master`     | nixos      | x86_64-linux   | the server of the Kubernetes cluster           |
| `k3s-node-1`     | nixos      | x86_64-linux   | the first agent of the Kubernetes cluster      |
| `web`            | nixos      | x86_64-linux   | the websites                                   |

## Applying the configuration

The hosts are deployed with [colmena](https://github.com/nix-community/colmena),
which builds their configuration and copies it to them. It is in the devshell:

```sh
colmena build                # build the configurations of the hosts
colmena apply --on <host>    # deploy the configuration of a host
colmena apply --on @network  # deploy the configuration of a group of hosts
colmena apply --on @kubernetes # deploy the configuration of the cluster
colmena apply --on @servers # deploy the configuration of the servers
colmena apply-local          # deploy the configuration of this machine
```

The hive of colmena is built in `modules/colmena.nix` from the modules of every
host: its `sshTarget` is split into the host, the user and the port of the
deployment. A host without an `sshTarget` is deployed on the machine it runs
on, with `colmena apply-local`.

The home-manager configuration of a host is part of its system: home-manager
runs inside NixOS and nix-darwin, so deploying a host deploys the home
configuration of its users as well.

The hosts which are neither NixOS nor nix-darwin, and the macOS, are deployed
by hand:

```sh
# the home configuration of the desktop
nix run .#home-manager -- switch --flake '.#legacyPackages.homeConfigurations."stevijo@DESKTOP-HPTLRBM"'

# the macOS machine
sudo nix run .#darwin-rebuild -- switch --flake .#darwinConfigurations.G56K599LK7
```

## Working on this configuration

```sh
just dev      # the devshell
just lint     # format the nix files
just check    # check the flake
just update   # update the flake inputs
```

A git flake only sees the files which are tracked by git, so a new module has
to be added (`git add`) before the flake picks it up.
