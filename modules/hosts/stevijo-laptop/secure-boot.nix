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

        # bootctl set-oneshot @current copies LoaderEntrySelected into LoaderEntryOneShot verbatim, without
        # checking that the entry still exists, and systemd-boot falls back to its ordinary default when it
        # cannot resolve the one-shot. That happens once the running generation ages out of
        # configurationLimit and its stub is garbage collected off the ESP: the resume boot measures a
        # different UKI, so PCR 4 is dropped again, and if that generation carries another kernel the
        # hibernation image is rejected and the session is lost. Nothing can be done about it from here,
        # since systemd-sleep discards our exit status, so only report it. An entry that is gone from the
        # ESP but still listed in the LoaderEntries EFI variable comes back as type "loader", which is why
        # the type is checked too.
        warn_if_booted_entry_is_gone() {
          if ! bootctl list --json=short 2>/dev/null |
            jq -e 'any(.[]; .isSelected == true and .type != "loader")' > /dev/null; then
            echo "The booted entry is no longer installed on the ESP, resuming will boot another" \
              "generation and may reject the hibernation image. Reboot to get back in sync, or raise" \
              "boot.lanzaboote.configurationLimit."
          fi
        }

        # systemd-sleep calls us as "$1 $2", $1 being pre or post and $2 the sleep operation. It reports the
        # operation it was asked to perform, so the suspend leg of suspend-then-hibernate is
        # indistinguishable from its hibernate leg. Pin on every operation that can reach hibernation, and
        # unpin on wake-up: after a real hibernation systemd-boot has already consumed the variable, and
        # after a wake-up that never got as far as hibernating this stops a stale pin from redirecting the
        # next reboot.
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
