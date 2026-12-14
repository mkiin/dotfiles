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
        dbPath = "/var/lib/airmonitor/airmonitor.sqlite";
        commonServiceConfig = {
          Type = "simple";
          User = "airmonitor";
          Group = "airmonitor";
          StateDirectory = "airmonitor";
          StateDirectoryMode = "0700";
          WorkingDirectory = "/var/lib/airmonitor";
          Restart = "on-failure";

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
            DB_PATH = dbPath;
            CORS_ORIGIN = "https://${domain}";
          };

          serviceConfig = commonServiceConfig // {
            ExecStart = lib.getExe pkg;
            RestartSec = "5s";
          };
        };

        systemd.services.airmonitor-collect = {
          description = "AirMonitor USB serial collector";
          wantedBy = [ "multi-user.target" ];
          environment = {
            DB_PATH = dbPath;
            SERIAL_DEVICE = "/dev/serial/by-id/usb-1a86_USB_Single_Serial_5C63001357-if00";
          };
          serviceConfig = commonServiceConfig // {
            ExecStart = lib.getExe' pkg "airmonitor-collect";
            RestartSec = "15s";
          };
        };
      };
  };
}
