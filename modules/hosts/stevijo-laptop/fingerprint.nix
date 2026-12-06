{ ... }:

{
  nixos.configurations.stevijo-laptop.module = { lib, pkgs, ... }: {

    services.pcscd.enable = true;
    services.fprintd.enable = true;
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if (action.id == "net.reactivated.fprint.device.verify") {
          return polkit.Result.YES;
        }
      });
    '';
    security.pam.services.login.fprintAuth = lib.mkForce true;
    services.dbus.packages = [ pkgs.gcr_4 ];
    services.udev.packages = [ pkgs.yubikey-personalization ];
  };
}
