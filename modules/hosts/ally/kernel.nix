{ ... }:

{
  nixos.configurations.ally.module = { lib, pkgs, ... }: {

    boot.kernelPackages = pkgs.jovianPackages.linuxPackages;

    boot.kernel.sysctl = {
      "kernel.sysrq" = 1;
      "kernel.split_lock_mitigate" = 0;
      "kernel.nmi_watchdog" = 0;
      "kernel.sched_bore" = "1";
    };

    boot.kernelModules = [
      "hid_nintendo"
      "hid_playstation"
      "iio_trig_hrtimer"
    ];

    boot.kernelParams = [
      "quiet"
      "splash"
      "amd_pstate=active"
      "rd.systemd.show_status=false"
      "amdgpu.gttsize=8128"
      "rd.udev.log_level=3"
      "rd.systemd.show_status=auto"
    ];

    boot.extraModprobeConfig = ''
      options mt7921e disable_aspm=1
      options mt7921_common disable_clc=1
    '';

    boot.consoleLogLevel = 0;
  };
}
