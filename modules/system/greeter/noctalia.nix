{ lib, ... }:
{
  den.aspects.system.greeter.noctalia = {
    nixos =
      { config, host, ... }:
      let
        inherit (config.services) displayManager xserver;
        users = builtins.attrNames host.users;
      in
      {
        services.displayManager.noctalia-greeter = {
          enable = true;
          passwordlessSyncUsers = users;

          settings = {
            session.default = displayManager.defaultSession;
            user.default = builtins.head users;
            keyboard.layout = xserver.xkb.layout;
            output.name = lib.mkIf (host.primaryOutput != null) host.primaryOutput;

            appearance = import ./_noctalia/appearance.nix;
          };
        };
      };

    homeManager.programs.noctalia.settings = {
      shell.greeter_sync.auto_sync = true;
      hooks.started = [ "noctalia msg greeter-sync" ];
    };
  };
}
