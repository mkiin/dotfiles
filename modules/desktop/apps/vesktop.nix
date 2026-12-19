{
  den.aspects.desktop.apps.vesktop = {
    noctalia-templates.community = [ "discord" ];

    homeManager = { config, ... }: {
      home.file = {
        "${config.xdg.configHome}/vesktop/settings.json".force = true;
        "${config.xdg.configHome}/vesktop/settings/settings.json".force = true;
      };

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
