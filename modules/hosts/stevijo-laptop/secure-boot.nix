{ inputs, ... }:

{
  nixos.configurations.stevijo-laptop.module = { config, pkgs, lib, ... }: {

    imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = 4;
      measuredBoot = {
        enable = true;
        pcrs = [
          0
          2
          4
          7
        ];
      };
    };

    nixpkgs.overlays = [
      (_: _: {
        kernelPackagesExtensions = [
          (final: _: {
            insyde-kernel-module = final.callPackage ../../packages/insyde-uefi-recovery.pkg.nix { };
          })
        ];
      })
    ];

    boot.extraModulePackages = with config.boot.kernelPackages; [
      insyde-kernel-module
    ];
    boot.kernelModules = [ "insyde_efivarfs_recovery" ];
    boot.extraModprobeConfig = ''
      options insyde_efivarfs_recovery seed_name=certdb seed_guid=59d1c24f-50f1-401a-b101-f33e0daed443 skip_non_runtime=1 expose=1
    '';

    boot.loader.systemd-boot.enable = lib.mkForce false;
  };
}
