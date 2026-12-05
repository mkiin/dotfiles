{
  den.aspects.system.hardware.backlight = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.brightnessctl ];
      };
  };
}
