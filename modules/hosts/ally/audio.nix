{ ... }:

{
  nixos.configurations.ally.module = { lib, pkgs, ... }:
    let
      alsa-ucm-conf = pkgs.alsa-ucm-conf.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./alsa-ucm-conf-tas2783.patch ];
      });
      alsa-lib = pkgs.alsa-lib.override {
        inherit alsa-ucm-conf;
      };
      pipewire = pkgs.jovianPackages.pipewire.override {
        inherit alsa-lib;
      };
    in
    {
      environment.variables.ALSA_CONFIG_UCM2 =
        "${alsa-ucm-conf}/share/alsa/ucm2";

      services.pipewire =
        {
          package = lib.mkForce pipewire;
          wireplumber.package = lib.mkForce (pkgs.jovianPackages.wireplumber.override {
            inherit pipewire;
          });

          # prevent buffer underruns
          extraConfig.pipewire."99-min-quantum"."context.properties"."default.clock.min-quantum" = 512;

          # headroom and start delay for AMD SoundWire
          wireplumber.extraConfig."51-amdsoundwire-fix" = {
            "monitor.alsa.rules" = [
              {
                matches = [
                  {
                    "node.name" = "~alsa_output.platform-amdsoundwire.*";
                  }
                ];
                actions.update-props = {
                  "session.suspend-timeout-seconds" = 0;
                  "api.alsa.headroom" = 1024;
                  "api.alsa.start-delay" = 500;
                };
              }
            ];
          };
        };
    };
}
