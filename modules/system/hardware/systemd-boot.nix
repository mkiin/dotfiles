{ lib, ... }:
{
  den.aspects.system.hardware.systemd-boot = {
    nixos = {
      boot.loader.systemd-boot = {
        enable = true;
        configurationLimit = lib.mkDefault 5;
        consoleMode = lib.mkDefault "max";
      };
      boot.loader.efi.canTouchEfiVariables = true;
      boot.loader.timeout = lib.mkDefault 3;
    };
  };
}
