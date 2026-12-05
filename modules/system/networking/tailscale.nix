{ lib, ... }:
{
  den.aspects.system.networking.tailscale = {
    persist.directories = [ "/var/lib/tailscale" ];

    nixos = {
      services.tailscale.enable = true;
    };

    ssh = {
      nixos = {
        services.tailscale.extraSetFlags = [ "--ssh" ];
      };
    };

    serve = {
      nixos =
        {
          config,
          pkgs,
          tailscale-serve,
          ...
        }:
        let
          servicesMap = lib.listToAttrs (
            map (e: {
              inherit (e) name;
              value = {
                endpoints."tcp:443" = e.target;
              };
            }) tailscale-serve
          );
          serve = config.services.tailscale.serve;
          tailscale = lib.getExe config.services.tailscale.package;
          mkServeCommand =
            name: service:
            "${tailscale} ${
              lib.escapeShellArgs [
                "serve"
                "--yes"
                "--service=svc:${name}"
                "--https=443"
                service.endpoints."tcp:443"
              ]
            }";
        in
        {
          services.tailscale.serve = {
            enable = true;
            services = servicesMap;
          };

          # The standard JSON format derives the incoming protocol from the target.
          # The CLI lets Serve terminate HTTPS before forwarding to an HTTP target.
          systemd.services.tailscale-serve.serviceConfig.ExecStart =
            lib.mkIf (serve.enable && serve.configFile == null)
              (
                lib.mkForce (
                  pkgs.writeShellScript "tailscale-serve-apply" ''
                    set -e
                    ${tailscale} wait --timeout=60s
                    ${lib.concatStringsSep "\n" (lib.mapAttrsToList mkServeCommand serve.services)}
                  ''
                )
              );
        };
    };
  };
}
