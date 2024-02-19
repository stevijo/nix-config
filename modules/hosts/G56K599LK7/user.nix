{ ... }:

{
  nixDarwin.configurations.G56K599LK7.module = { config, ... }: {

    users.users."${config.username}".home = "/Users/${config.username}";
    system.primaryUser = "${config.username}";
    system.defaults.dock.show-recents = false;
    security.pam.services.sudo_local.touchIdAuth = true;
  };
}
