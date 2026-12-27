{
  den.aspects.system.greeter.sddm.nixos =
    { pkgs, ... }:
    let
      wallpaper = ../../../wallpaper/yukinoshita_yukino__yahari_ore_no_seishun_lovecome_wa_machigatteiru.__051d70f5.png;
      theme = pkgs.sddm-astronaut.override {
        themeConfig = {
          Background = "${wallpaper}";
          FormPosition = "left";
          HaveFormBackground = true;
          PartialBlur = false;
        };
      };
    in
    {
      environment.systemPackages = [ theme ];

      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
        theme = "sddm-astronaut-theme";
        extraPackages = [ theme ];
      };
    };
}
