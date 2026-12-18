{ lib, ... }:
let
  rcloneConfig = [ "rclone-config.service" ];
  backupTimer = {
    Unit.Description = "Schedule the Nextcloud backup";
    Timer = {
      OnCalendar = "*:0/15";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
in
{
  den.aspects.services.nextcloud.backup = {
    homeManager =
      {
        config,
        pkgs,
        user,
        ...
      }:
      let
        facefusionDir = "${config.home.homeDirectory}/ghq/github.com/${user.userName}/facefusion/media";
        stateDir = "%S/nextcloud-sync-facefusion";
        bisync = lib.concatStringsSep " " [
          "${lib.getExe pkgs.rclone} bisync ${lib.escapeShellArg facefusionDir} nextcloud:Backup/Yukino/Facefusion"
          "--workdir ${stateDir} --recover --resilient --max-lock 2m"
        ];
      in
      {
        systemd.user.services.nextcloud-sync-facefusion-init = {
          Unit = {
            Description = "Initialize FaceFusion media sync history";
            ConditionPathExists = "!${stateDir}/initialized";
            ConditionPathIsDirectory = facefusionDir;
            Requires = rcloneConfig;
            After = rcloneConfig;
          };
          Service = {
            Type = "oneshot";
            StateDirectory = "nextcloud-sync-facefusion";
            ExecStart = "${bisync} --resync-mode path2 --backup-dir1 ${stateDir}/initial-backup";
            ExecStartPost = "${pkgs.coreutils}/bin/touch ${stateDir}/initialized";
          };
        };

        systemd.user.services.nextcloud-sync-facefusion = {
          Unit = {
            Description = "Sync FaceFusion media with Nextcloud";
            ConditionPathIsDirectory = facefusionDir;
            Requires = [ "nextcloud-sync-facefusion-init.service" ];
            After = rcloneConfig ++ [ "nextcloud-sync-facefusion-init.service" ];
          };
          Service = {
            Type = "oneshot";
            ExecStart = "${bisync} --track-renames --max-delete-renames-aware";
          };
        };

        systemd.user.timers.nextcloud-sync-facefusion = {
          Unit.Description = "Check Nextcloud for FaceFusion media changes";
          Timer = {
            OnStartupSec = "10s";
            OnUnitInactiveSec = "1min";
            AccuracySec = "5s";
          };
          Install.WantedBy = [ "timers.target" ];
        };

        systemd.user.services.nextcloud-backup-screenshot = {
          Unit = {
            Description = "Copy screenshots to Nextcloud";
            Requires = rcloneConfig;
            After = rcloneConfig;
          };
          Service = {
            Type = "oneshot";
            WorkingDirectory = config.xdg.userDirs.extraConfig.SCREENSHOTS;
            ExecStart = "${pkgs.rclone}/bin/rclone copy . nextcloud:Backup/Yukino/Screenshot";
          };
        };
        systemd.user.timers.nextcloud-backup-screenshot = backupTimer;
      };
  };
}
