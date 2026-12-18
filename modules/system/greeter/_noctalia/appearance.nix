let
  wallpaperPath = ../../../../wallpaper/yukinoshita_yukino__yahari_ore_no_seishun_lovecome_wa_machigatteiru.__051d70f5.png;
in
{
  hide_logo = true;

  wallpaper = {
    path = "${wallpaperPath}";
    fill_mode = "crop";
  };

  palette = {
    primary = "#c3c4e2";
    on_primary = "#2c2f46";
    secondary = "#c6c5d2";
    on_secondary = "#2f303a";
    tertiary = "#e1bcd2";
    on_tertiary = "#41293a";
    error = "#ffb4ab";
    on_error = "#690005";
    surface = "#131315";
    on_surface = "#e5e1e4";
    surface_variant = "#46464d";
    on_surface_variant = "#c7c5cd";
    outline = "#919097";
    shadow = "#000000";
    hover = "#e1bcd2";
    on_hover = "#41293a";
  };
}
