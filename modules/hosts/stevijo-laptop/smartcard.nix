{ ... }:

{
  nixos.configurations.stevijo-laptop.module = { lib, pkgs, ... }:
    let
      pkcs11Path = "${pkgs.yubico-piv-tool}/lib/libykcs11.so.2.7.3";
    in
    {

      programs.gnupg.agent = {
        enable = true;
        enableSSHSupport = false;
      };

      programs.ssh.startAgent = true;
      programs.ssh.agentPKCS11Whitelist = pkcs11Path;
      home-manager.sharedModules = [
        (
          { ... }: {
            programs.zsh.initContent = ''
              alias ss='ssh-add -s ${pkcs11Path}'
            '';
          }
        )
      ];

      services.gvfs.enable = true;
      services.blueman.enable = true;
    };
}
