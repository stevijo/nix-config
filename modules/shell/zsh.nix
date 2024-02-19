{ ... }:

{
  homeManager.modules.shell = { config, lib, pkgs, ... }: {

    programs.fzf.enable = true;
    programs.jq.enable = true;
    programs.htop.enable = true;

    programs.zsh = {
      history.path = lib.mkDefault "/${if pkgs.stdenv.hostPlatform.isDarwin
        then 
          "Users"
        else
        "home"}/${config.home.username}/.histfile";
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      enableCompletion = true;
      initContent = ''
        source <(kubectl completion zsh)
        source <(k9s completion zsh)
      '';
      oh-my-zsh = {
        enable = true;
        theme = "agnoster";
        plugins = [
          "jump"
        ];
      };
    };
  };
}
