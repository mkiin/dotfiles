{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.modules.desktop.wallpaper-tagger;
in
{
  options.modules.desktop.wallpaper-tagger.enable =
    lib.mkEnableOption "local GPU inference for wallpaper tags";

  config = lib.mkIf cfg.enable {
    home.packages = [ (pkgs.callPackage ./package.nix { }) ];
  };
}
