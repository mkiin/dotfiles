{ lib, ... }:
{
  den.aspects.system.networking.networkmanager = {
    persist.directories = [ "/etc/NetworkManager/system-connections" ];

    nixos =
      { host, ... }:
      {
        networking.networkmanager.enable = true;

        networking.wireless.iwd.enable = lib.mkIf (host.name == "yui") true;
        networking.networkmanager.wifi.backend = lib.mkIf (host.name == "yui") "iwd";
      };
  };
}
