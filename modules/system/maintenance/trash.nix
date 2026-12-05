{ lib, ... }:
let
  retentionDays = 30;
in
{
  den.aspects.system.maintenance.trash = {
    nixos =
      {
        config,
        host,
        pkgs,
        ...
      }:
      let
        primaryUser = builtins.head (builtins.attrNames host.users);
        homeDirectory = config.users.users.${primaryUser}.home;
      in
      {
        environment.systemPackages = [ pkgs.trash-cli ];

        systemd.services.trash-empty = {
          description = "Purge trash items older than ${toString retentionDays} days";
          after = [ "local-fs.target" ];
          unitConfig.RequiresMountsFor = [ homeDirectory ];
          environment = {
            HOME = homeDirectory;
            XDG_DATA_HOME = "${homeDirectory}/.local/share";
          };
          serviceConfig = {
            Type = "oneshot";
            User = primaryUser;
            ExecStart = "${lib.getExe' pkgs.trash-cli "trash-empty"} ${toString retentionDays} -f";
          };
        };

        systemd.timers.trash-empty = {
          description = "Daily trash retention cleanup";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnCalendar = "daily";
            RandomizedDelaySec = "15min";
            Persistent = true;
          };
        };
      };
  };
}
