{ den, lib, ... }:
let
  inherit (den.lib.policy) when;
in
{
  den.aspects.system.xdg = {
    homeManager =
      {
        config,
        host,
        pkgs,
        ...
      }:
      lib.mkMerge [
        {
          xdg = {
            enable = true;
            cacheHome = "${config.home.homeDirectory}/.cache";
            configHome = "${config.home.homeDirectory}/.config";
            dataHome = "${config.home.homeDirectory}/.local/share";
            stateHome = "${config.home.homeDirectory}/.local/state";
          };
        }
        (lib.mkIf (host.hasAspect den.aspects.role.desktop) {
          xdg = {
            userDirs = {
              enable = true;
              setSessionVariables = true;
              createDirectories = true;
              extraConfig = {
                SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
              };
            };

            autostart = {
              enable = true;
              entries = [ ];
            };

            mimeApps.enable = true;
          };

          home.packages = [ pkgs.xdg-utils ];
        })
      ];

    includes = [
      (when ({ hasAspect, ... }: hasAspect den.aspects.role.desktop) {
        nixos =
          { pkgs, ... }:
          {
            xdg = {
              autostart.enable = lib.mkDefault true;
              menus.enable = lib.mkDefault true;
              mime.enable = lib.mkDefault true;
              icons.enable = lib.mkDefault true;
            };

            xdg.portal = {
              enable = true;
              xdgOpenUsePortal = true;
              config.common.default = [ "gtk" ];
              extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
            };
          };
      })
    ];
  };
}
