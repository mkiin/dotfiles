{ den, ... }:
let
  inherit (den.lib.policy) when;
in
{
  den.aspects.system.networking.wake-on-lan = {
    includes = [
      (when ({ hasAspect, ... }: hasAspect den.aspects.role.server) {
        nixos =
          { pkgs, ... }:
          {
            environment.systemPackages = [ pkgs.wakeonlan ];
          };
      })

      (when ({ hasAspect, ... }: hasAspect den.aspects.role.desktop) {
        nixos = {
          networking.networkmanager.connectionConfig."ethernet.wake-on-lan" = 64;
        };
      })
    ];
  };
}
