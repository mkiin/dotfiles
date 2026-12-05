{ lib, ... }:
{
  den.aspects.system.hardware.smart = {
    nixos = {
      services.smartd.enable = lib.mkDefault true;
    };
  };
}
