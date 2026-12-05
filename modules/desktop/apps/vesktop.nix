{
  den.aspects.desktop.apps.vesktop = {
    noctalia-templates.community = [ "discord" ];

    homeManager = {
      programs.vesktop = {
        enable = true;

        settings = {
          tray = true;
          minimizeToTray = true;
          hardwareAcceleration = true;
          arRPC = true;
        };
        vencord.settings.enabledThemes = [ "noctalia.theme.css" ];
      };
    };
  };
}
