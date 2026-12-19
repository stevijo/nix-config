# Audio setup for the Steam session, using the vendor PipeWire builds.
#
# Merged into `nixos.modules.jovian`.
{ ... }:

{
  nixos.modules.jovian = { pkgs, ... }: {
    services.pulseaudio.enable = false;

    services.pipewire = {
      enable = true;
      package = pkgs.jovianPackages.pipewire;
      pulse.enable = true;
      alsa.enable = true;
      wireplumber.package = pkgs.jovianPackages.wireplumber;
    };
  };
}
