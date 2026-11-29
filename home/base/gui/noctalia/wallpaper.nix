{ config, myvars, ... }:
let
  wallpaperDir = "${config.home.homeDirectory}/${myvars.dotfilesdir}/wallpaper";
in
{
  programs.noctalia.settings.wallpaper = {
    enabled = true;
    directory = wallpaperDir;
    default.path = "${wallpaperDir}/yukinoshita_yukino__yahari_ore_no_seishun_lovecome_wa_machigatteiru.__051d70f5.png";
    fill_mode = "crop";
    transition = [
      "fade"
      # "disc"
      # "stripes"
    ];
    transition_duration = 800;
    transition_on_startup = false;
    automation = {
      # enabled = true;
      interval_seconds = 3600;
      order = "alphabetical";
    };
  };
}
