{ lib, ... }:
{
  den.aspects.system.maintenance.journal = {
    persist.directories = [ "/var/log/journal" ];

    nixos = {
      services.journald.settings.Journal = {
        Storage = lib.mkDefault "persistent";
        SystemMaxUse = lib.mkDefault "512M";
        MaxRetentionSec = lib.mkDefault "14day";
      };
    };
  };
}
