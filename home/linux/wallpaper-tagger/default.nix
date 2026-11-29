{
  config,
  lib,
  myvars,
  pkgs,
  ...
}:
let
  cfg = config.modules.desktop.wallpaper-tagger;
  wallpaperDir = "${config.home.homeDirectory}/${myvars.dotfilesdir}/wallpaper";
  tagger = pkgs.callPackage ./package.nix { inherit wallpaperDir; };
in
{
  options.modules.desktop.wallpaper-tagger.enable =
    lib.mkEnableOption "local GPU inference for wallpaper tags";

  config = lib.mkIf cfg.enable {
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
}
