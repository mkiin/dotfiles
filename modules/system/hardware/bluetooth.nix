{
  den.aspects.system.hardware.bluetooth = {
    persist.directories = [ "/var/lib/bluetooth" ];

    nixos = {
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
      };
    };
  };
}
