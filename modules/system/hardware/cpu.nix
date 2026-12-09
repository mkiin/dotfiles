{ lib, ... }:
{
  den.aspects.system.hardware.cpu.amd = {
    nixos =
      { config, pkgs, ... }:
      {
        hardware.enableRedistributableFirmware = true;
        hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

        powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";
        boot.kernelModules = [ "k10temp" ];
        environment.systemPackages = [ pkgs.lm_sensors ];
      };
  };
}
