{ den, lib, ... }:
{
  den.aspects.desktop.wallpaper = {
    homeManager =
      { config, user, ... }:
      let
        wallpaperDir = "${config.home.homeDirectory}/${user.dotfilesDir}/wallpaper";
      in
      {
        programs.noctalia.settings.wallpaper = {
          enabled = true;
          directory = wallpaperDir;
          default.path = "${wallpaperDir}/yukinoshita_yukino__yahari_ore_no_seishun_lovecome_wa_machigatteiru.__051d70f5.png";
          fill_mode = "crop";
          transition = [ "fade" ];
          transition_duration = 800;
          transition_on_startup = false;
          automation = {
            interval_seconds = 3600;
            order = "alphabetical";
          };
        };
      };

    tagger = {
      homeManager =
        {
          config,
          pkgs,
          user,
          ...
        }:
        let
          wallpaperDir = "${config.home.homeDirectory}/${user.dotfilesDir}/wallpaper";
          tagger = pkgs.callPackage ./_tagger/package.nix { inherit wallpaperDir; };
        in
        {
          home.packages = [ tagger ];

          systemd.user.services.wallpaper-tagger = {
            Unit = {
              Description = "Tag and rename new wallpaper images";
              ConditionPathIsDirectory = wallpaperDir;
            };
            Service = {
              Type = "oneshot";
              WorkingDirectory = wallpaperDir;
              ExecStart = "${lib.getExe tagger} --dir";
            };
          };
        };
    };

    sync = {
      homeManager =
        {
          config,
          host,
          pkgs,
          user,
          ...
        }:
        let
          hasTagger = host.hasAspect den.aspects.desktop.wallpaper.tagger;
          taggerDep = lib.optional hasTagger "wallpaper-tagger.service";
          wallpaperDir = "${config.home.homeDirectory}/${user.dotfilesDir}/wallpaper";
          stateDir = "%S/wallpaper-sync";
          bisync = lib.concatStringsSep " " [
            "${lib.getExe pkgs.rclone} bisync ${lib.escapeShellArg wallpaperDir} nextcloud:Pictures/Wallpaper"
            "--workdir ${stateDir} --recover --resilient --max-lock 2m"
            "--exclude /yukino-yukinoshita-cute-close-up.png --exclude .gitkeep"
          ];
        in
        {
          systemd.user.services.wallpaper-sync-init = {
            Unit = {
              Description = "Initialize wallpaper sync history";
              ConditionPathExists = "!${stateDir}/initialized";
              Requires = [ "rclone-config.service" ] ++ taggerDep;
              After = [ "rclone-config.service" ] ++ taggerDep;
              ConditionPathIsDirectory = wallpaperDir;
            };
            Service = {
              Type = "oneshot";
              StateDirectory = "wallpaper-sync";
              ExecStart = "${bisync} --resync-mode path2 --backup-dir1 ${stateDir}/initial-backup";
              ExecStartPost = "${pkgs.coreutils}/bin/touch ${stateDir}/initialized";
            };
          };

          systemd.user.services.wallpaper-sync = {
            Unit = {
              Description = "Sync wallpapers with Nextcloud";
              Requires = [ "wallpaper-sync-init.service" ] ++ taggerDep;
              After = [ "wallpaper-sync-init.service" ] ++ taggerDep;
              ConditionPathIsDirectory = wallpaperDir;
            };
            Service = {
              Type = "oneshot";
              ExecStart = "${bisync} --track-renames --max-delete-renames-aware";
            };
          };

          systemd.user.paths.wallpaper-sync = {
            Unit.Description = "Watch for local wallpaper changes";
            Path.PathChanged = wallpaperDir;
            Install.WantedBy = [ "default.target" ];
          };

          systemd.user.timers.wallpaper-sync = {
            Unit.Description = "Check Nextcloud for wallpaper changes";
            Timer = {
              OnStartupSec = "10s";
              OnUnitInactiveSec = "1min";
              AccuracySec = "5s";
            };
            Install.WantedBy = [ "timers.target" ];
          };
        };
    };
  };
}
