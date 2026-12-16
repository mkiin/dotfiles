{ inputs, ... }:
{
  den.aspects.gaming.local = {
    nixos = {
      imports = [ inputs.aagl.nixosModules.default ];

      # Windows NT synchronization primitives for Proton / Wine (Linux 6.14+).
      boot.kernelModules = [ "ntsync" ];

      programs.steam = {
        enable = true;
        protontricks.enable = true;
        extest.enable = true;
      };
      programs.gamescope.enable = true;
      programs.gamemode.enable = true;
      programs.honkers-railway-launcher.enable = true;
      programs.sleepy-launcher.enable = true;
    };

    homeManager = {
      xdg.mimeApps.defaultApplications."x-scheme-handler/steam" = [ "steam.desktop" ];
    };
  };
}
