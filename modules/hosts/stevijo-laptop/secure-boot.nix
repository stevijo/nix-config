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

    environment.etc."systemd/system-sleep/pin-boot-entry-across-hibernation" = {
      mode = "0544";
      text = ''
        #!/usr/bin/env ${lib.getExe pkgs.bash}
        set -euo pipefail

        warn_if_booted_entry_is_gone() {
          if ! bootctl list --json=short 2>/dev/null |
            jq -e 'any(.[]; .isSelected == true and .type != "loader")' > /dev/null; then
            echo "The booted entry is no longer installed on the ESP, resuming will boot another" \
              "generation and may reject the hibernation image. Reboot to get back in sync, or raise" \
              "boot.lanzaboote.configurationLimit."
          fi
        }

        case "''${1:-} ''${2:-}" in
          "pre hibernate" | "pre hybrid-sleep" | "pre suspend-then-hibernate")
            warn_if_booted_entry_is_gone
            bootctl set-oneshot @current || echo "Failed to pin the booted entry, continuing."
            ;;
          "post hibernate" | "post hybrid-sleep" | "post suspend-then-hibernate")
            bootctl set-oneshot "" || echo "Failed to unpin the booted entry, continuing."
            ;;
        esac
      '';
    };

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
