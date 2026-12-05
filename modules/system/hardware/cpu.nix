{ lib, ... }:
{
  den.aspects.system.hardware.cpu = {
    amd = {
      nixos =
        { config, ... }:
        {
          hardware.enableRedistributableFirmware = true;
          hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
        };
    };

    amd-sensors = {
      nixos =
        { pkgs, ... }:
        {
          boot.kernelModules = [ "k10temp" ];
          environment.systemPackages = [ pkgs.lm_sensors ];
        };
    };
  };
}
