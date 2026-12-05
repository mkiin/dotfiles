{
  den.aspects.system.hardware.kernel = {
    nixos =
      { pkgs, ... }:
      {
        boot.kernelPackages = pkgs.linuxPackages_latest;
      };
  };
}
