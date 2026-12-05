{ inputs, ... }:
{
  den.aspects.system.storage.ext4 = {
    nixos = {
      imports = [ inputs.disko.nixosModules.disko ];

      boot.tmp.cleanOnBoot = true;

      boot.supportedFilesystems = [
        "btrfs"
        "ext4"
        "xfs"
        "ntfs"
        "fat"
        "vfat"
        "exfat"
      ];
    };
  };
}
