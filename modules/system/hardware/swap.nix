{ lib, ... }:
{
  den.aspects.system.hardware.swap = {
    zram = {
      nixos = {
        zramSwap = {
          enable = true;
          algorithm = "zstd";
          memoryPercent = lib.mkDefault 50;
        };
        systemd.oomd.enable = true;
      };
    };

    zswap = {
      nixos = {
        boot.zswap.enable = true;
        boot.kernel.sysctl."vm.swappiness" = lib.mkDefault 100;
      };
    };
  };
}
