{
  den.aspects.desktop.wayland = {
    homeManager = {
      home.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        MOZ_ENABLE_WAYLAND = "1";
        MOZ_WEBRENDER = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        QT_QPA_PLATFORM = "wayland;xcb";
        QT_AUTO_SCREEN_SCALE_FACTOR = "1";
        SDL_VIDEODRIVER = "wayland";
        GDK_BACKEND = "wayland";
        XDG_SESSION_TYPE = "wayland";
      };
    };
  };
}
