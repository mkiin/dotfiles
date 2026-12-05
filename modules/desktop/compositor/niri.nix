{ lib, ... }:
{
  den.aspects.desktop.compositor.niri = {
    noctalia-templates.builtin = [ "niri" ];

    nixos = {
      programs.niri.enable = true;
      services.displayManager.noctalia-greeter.settings.session.default = lib.mkDefault "niri";
    };

    homeManager =
      { osConfig, ... }:
      {
        wayland.windowManager.niri = {
          enable = true;
          # NixOS installs the niri-session units and portal backend.
          systemd.enable = false;
          portalPackage = null;
          checkConfig = true;
          settings.input.keyboard.xkb = {
            layout = osConfig.services.xserver.xkb.layout;
            options = "caps:none";
          };
          extraConfig = ''
            include "${./_niri/config.kdl}"
          ''
          + builtins.readFile ./_niri/rules.kdl
          + "\nbinds {\n"
          + builtins.readFile ./_niri/binds.kdl
          + "\n}\n";
        };
      };
  };
}
