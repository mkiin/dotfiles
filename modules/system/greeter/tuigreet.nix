{ lib, ... }:
{
  den.aspects.system.greeter.tuigreet = {
    nixos =
      { config, pkgs, ... }:
      let
        inherit (config.services.displayManager) defaultSession sessionData;
        waylandSessions = "${sessionData.desktops}/share/wayland-sessions";
        # tuigreet selects the first session alphabetically. Give it the configured default.
        sessions =
          if defaultSession == null then
            waylandSessions
          else
            pkgs.linkFarm "tuigreet-sessions" {
              "${defaultSession}.desktop" = "${waylandSessions}/${defaultSession}.desktop";
            };
      in
      {
        services.greetd = {
          enable = true;
          useTextGreeter = true;
          settings.default_session.command = "${lib.getExe pkgs.tuigreet} --sessions ${sessions}";
        };
      };
  };
}
