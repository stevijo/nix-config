{ config, ... }:

{
  homeManager.configurations."stevijo@DESKTOP-HPTLRBM".module = { pkgs, ... }: {
    imports = [
      config.homeManager.modules.base
      config.homeManager.modules.neovim
      config.homeManager.modules.shell
    ];

    programs.zsh.initContent = ''
      ssh_pid=$(pidof ssh-agent)

      alias ss='ssh-add -s ${pkgs.yubico-piv-tool}/lib/libykcs11.so.2.7.3'

      # If the agent is not running, start it, and save the environment to a file
      if [ "$ssh_pid" = "" ]; then
        ssh_env="$(${pkgs.openssh}/bin/ssh-agent -s -P ${pkgs.yubico-piv-tool}/lib/libykcs11.so.2.7.3)"
        echo "$ssh_env" | head -n 2 | tee ~/.ssh_agent_env > /dev/null
      fi

      # Load the environment from the file
      if [ -f ~/.ssh_agent_env ]; then
        eval "$(cat ~/.ssh_agent_env)"
      fi 
    '';

    programs.zsh.profileExtra = ''
        if [ -e /home/stevijo/.nix-profile/etc/profile.d/nix.sh ]; then
           . /home/stevijo/.nix-profile/etc/profile.d/nix.sh;
        fi
    '';

    home.username = "stevijo";

    home.stateVersion = "26.05";
  };
}
