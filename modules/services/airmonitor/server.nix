{ inputs, lib, ... }:
let
  name = "airmonitor";
  domain = "${name}.tailb6cf85.ts.net";
  port = 3000;
in
{
  den.aspects.services.airmonitor.server = {
    persist.directories = [
      "/var/lib/airmonitor"
    ];

    tailscale-serve = [
      {
        inherit name;
        target = "http://127.0.0.1:${toString port}";
      }
    ];

    service-endpoints = [
      {
        service = name;
        inherit domain;
      }
    ];

    nixos =
      { pkgs, ... }:
      let
        pkg = inputs.airmonitor.packages.${pkgs.stdenv.hostPlatform.system}.web;
      in
      {
        users.groups.airmonitor = { };
        users.users.airmonitor = {
          isSystemUser = true;
          group = "airmonitor";
          extraGroups = [ "dialout" ];
          home = "/var/lib/airmonitor";
          createHome = true;
          homeMode = "700";
        };

        systemd.services.airmonitor = {
          description = "AirMonitor Web Dashboard";
          wantedBy = [ "multi-user.target" ];
          after = [ "network.target" ];

          environment = {
            NODE_ENV = "production";
            HOST = "127.0.0.1";
            PORT = toString port;
            DB_PATH = "/var/lib/airmonitor/airmonitor.sqlite";
            CORS_ORIGIN = "https://${domain}";
          };

          serviceConfig = {
            Type = "simple";
            User = "airmonitor";
            Group = "airmonitor";
            StateDirectory = "airmonitor";
            StateDirectoryMode = "0700";
            WorkingDirectory = "/var/lib/airmonitor";
            ExecStart = lib.getExe pkg;
            Restart = "on-failure";
            RestartSec = "5s";

            NoNewPrivileges = true;
            PrivateTmp = true;
            ProtectSystem = "strict";
            ProtectHome = true;
            ProtectKernelTunables = true;
            ProtectKernelModules = true;
            ProtectControlGroups = true;
            RestrictSUIDSGID = true;
            LockPersonality = true;
          };
        };
      };
  };
}
