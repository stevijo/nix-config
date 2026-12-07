# The devshell, for working on this configuration.
{ config, ... }:

{
  perSystem = { config, pkgs, ... }: {
    devShells.default = pkgs.mkShell {
      name = "nix-config-shell";
      meta.description = "Shell environment for modifying this Nix configuration";
      packages = with pkgs; [
        sops
        ssh-to-age
        just
        nixd
        nixpkgs-fmt
      ] ++ [
        # The colmena of the flake, which reads the hive of the flake. The
        # one of nixpkgs is too old for it.
        config.packages.colmena
      ];
    };
  };
}
