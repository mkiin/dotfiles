{ config, ... }:
{
  disko.devices.disk.system = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-GMK_512GB_AA202608173102";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          device = config.disko.devices.disk.system.device + "-part1";
          priority = 1;
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [
              "fmask=0077"
              "dmask=0077"
            ];
          };
        };
        swap = {
          device = config.disko.devices.disk.system.device + "-part2";
          priority = 2;
          size = "4G";
          content.type = "swap";
        };
        root = {
          device = config.disko.devices.disk.system.device + "-part3";
          priority = 3;
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/";
          };
        };
      };
    };
  };
}
