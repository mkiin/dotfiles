{
  den,
  inputs,
  lib,
  ...
}:
{
  den.aspects.system.storage.impermanence = {
    nixos =
      {
        host,
        persist,
        pkgs,
        ...
      }:
      {
        imports = [ inputs.impermanence.nixosModules.impermanence ];

        environment.persistence."/persist" = {
          hideMounts = true;
          directories = lib.unique (
            [
              "/etc/ssh"
              "/var/lib/nixos"
              "/var/lib/systemd/coredump"
            ]
            ++ lib.concatMap (e: e.directories) persist
          );
          files = [
            "/etc/machine-id"
          ];
        };

        boot.initrd.systemd.services.rollback-root =
          lib.mkIf (host.hasAspect den.aspects.system.storage.btrfs)
            {
              description = "Roll back btrfs @root to @root-blank";
              wantedBy = [ "initrd.target" ];
              after = [ "dev-disk-by\\x2dlabel-nixos.device" ];
              requires = [ "dev-disk-by\\x2dlabel-nixos.device" ];
              before = [ "sysroot.mount" ];
              path = [
                pkgs.btrfs-progs
                pkgs.util-linux
                pkgs.coreutils
              ];
              unitConfig.DefaultDependencies = "no";
              serviceConfig.Type = "oneshot";
              script = ''
                mkdir -p /btrfs_tmp
                mount -t btrfs -o subvolid=5 /dev/disk/by-label/nixos /btrfs_tmp

                delete_subvolume_recursively() {
                  for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
                    delete_subvolume_recursively "/btrfs_tmp/$i"
                  done
                  btrfs subvolume delete "$1"
                }

                if [ -e /btrfs_tmp/@root ]; then
                  delete_subvolume_recursively /btrfs_tmp/@root
                fi

                btrfs subvolume snapshot /btrfs_tmp/@root-blank /btrfs_tmp/@root
                umount /btrfs_tmp
              '';
            };
      };
  };
}
