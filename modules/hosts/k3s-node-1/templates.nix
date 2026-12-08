{ ... }:

{
  nixos.configurations.k3s-node-1.extensions = { config, lib, prev, pkgs, ... }:
    let
      startScript = prev.config.systemd.services.k3s.serviceConfig.ExecStart;
    in
    {
      systemd.services = {
        # The service which reads the rendered file waits for the secrets.
        "k3s" = {
          after = [ "sops-install-secrets.service" ];
          requires = [ "sops-install-secrets.service" ];
          serviceConfig.ExecStart = lib.mkForce "${pkgs.bash}/bin/bash ${config.sops.templates."k3s-start.sh".path}";
        };
      };

      sops.templates."k3s-start.sh" = {
        file =
          let
            script = pkgs.writeShellApplication {
              name = "start-it";
              text = startScript;
            };
          in
          "${script}/bin/start-it";
        mode = "0500";
      };
    };
}
