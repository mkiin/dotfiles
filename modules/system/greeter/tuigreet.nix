{ lib, ... }:
{
  den.aspects.system.greeter.tuigreet.nixos =
    { config, pkgs, ... }:
    let
      inherit (config.services.displayManager) defaultSession sessionData;

      # tuigreet selects the first session alphabetically.
      session = "${defaultSession}.desktop";
      sessions = pkgs.linkFarm "tuigreet-sessions" {
        ${session} = "${sessionData.desktops}/share/wayland-sessions/${session}";
      };
    in
    {
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings.default_session.command = "${lib.getExe pkgs.tuigreet} --sessions ${sessions}";
      };
    };
}
