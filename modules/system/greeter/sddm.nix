{ lib, ... }:
{
  den.aspects.system.greeter.sddm.nixos =
    { host, pkgs, ... }:
    let
      westonIni = pkgs.writeText "weston.ini" ''
        [output]
        name=DP-2
        mode=off
      '';
      theme = pkgs.sddm-astronaut.override {
        themeConfig = import ./_sddm/appearance.nix;
      };
    in
    {
      environment.systemPackages = [ theme ];

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        settings.Wayland.CompositorCommand = lib.mkIf (
          host.name == "yukino"
        ) "${lib.getExe pkgs.weston} --shell=kiosk -c ${westonIni}";
        theme = "sddm-astronaut-theme";
        extraPackages = [ theme ];
      };
    };
}
