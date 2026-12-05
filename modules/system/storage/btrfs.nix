{ inputs, ... }:
{
  den.aspects.system.storage.btrfs = {
    nixos =
      { host, ... }:
      {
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

        disko.devices = {
          disk.main = {
            type = "disk";
            device = host.diskDevice;
            content = {
              type = "gpt";
              partitions = {
                ESP = {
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
                root = {
                  priority = 2;
                  size = "100%";
                  content = {
                    type = "btrfs";
                    extraArgs = [
                      "-L"
                      "nixos"
                      "-f"
                    ];
                    postCreateHook = ''
                      MNTPOINT=$(mktemp -d)
                      mount -t btrfs -o subvol=/ /dev/disk/by-partlabel/disk-main-root "$MNTPOINT"
                      btrfs subvolume snapshot -r "$MNTPOINT/@root" "$MNTPOINT/@root-blank"
                      umount "$MNTPOINT"
                      rmdir "$MNTPOINT"
                    '';
                    subvolumes = {
                      "/@root" = {
                        mountpoint = "/";
                        mountOptions = [
                          "compress=zstd"
                          "noatime"
                        ];
                      };
                      "/@nix" = {
                        mountpoint = "/nix";
                        mountOptions = [
                          "compress=zstd"
                          "noatime"
                        ];
                      };
                      "/@home" = {
                        mountpoint = "/home";
                        mountOptions = [
                          "compress=zstd"
                          "noatime"
                        ];
                      };
                      "/@persist" = {
                        mountpoint = "/persist";
                        mountOptions = [
                          "compress=zstd"
                          "noatime"
                        ];
                      };
                      "/@snapshots" = {
                        mountpoint = "/.snapshots";
                        mountOptions = [
                          "compress=zstd"
                          "noatime"
                        ];
                      };
                    };
                  };
                };
              };
            };
          };
        };

        fileSystems."/nix".neededForBoot = true;
        fileSystems."/home".neededForBoot = true;
        fileSystems."/persist".neededForBoot = true;

        fileSystems."/mnt/btrfs-root" = {
          device = "/dev/disk/by-label/nixos";
          fsType = "btrfs";
          options = [
            "subvolid=5"
            "compress=zstd"
            "noatime"
          ];
        };

        services.btrfs.autoScrub = {
          enable = true;
          interval = "monthly";
          fileSystems = [ "/" ];
        };

        services.fstrim.enable = true;

        services.btrbk.instances.local = {
          onCalendar = "hourly";
          settings = {
            snapshot_preserve_min = "6h";
            snapshot_preserve = "24h 7d 3m";
            volume."/mnt/btrfs-root" = {
              snapshot_dir = "@snapshots";
              subvolume = {
                "@home" = { };
                "@persist" = { };
              };
            };
          };
        };
      };
  };
}
