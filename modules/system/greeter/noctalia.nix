{ lib, ... }:
let
  greeterWallpaper = ../../../wallpaper/yukinoshita_yukino__yahari_ore_no_seishun_lovecome_wa_machigatteiru.__051d70f5.png;
in
{
  den.aspects.system.greeter.noctalia = {
    nixos =
      { config, host, ... }:
      let
        inherit (config.services.displayManager) defaultSession;
        userNames = builtins.attrNames host.users;
      in
      {
        services.displayManager.noctalia-greeter = {
          enable = true;
          passwordlessSyncUsers = userNames;
          settings = {
            session.default = lib.mkIf (defaultSession != null) defaultSession;
            user.default = builtins.head userNames;
            keyboard.layout = config.services.xserver.xkb.layout;
            output.name = lib.mkIf (host.primaryOutput != null) host.primaryOutput;

            appearance = {
              hide_logo = true;
              wallpaper = {
                path = "${greeterWallpaper}";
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
            };
          };
        };
      };

    homeManager = {
      programs.noctalia.settings = {
        shell.greeter_sync.auto_sync = true;
        hooks.started = [ "noctalia msg greeter-sync" ];
      };
    };
  };
}
