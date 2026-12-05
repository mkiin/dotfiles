{ den, lib, ... }:
let
  inherit (den.lib.policy) when;
in
{
  den.aspects.system.hardware.power = {
    includes = [
      (when ({ hasAspect, ... }: hasAspect den.aspects.role.desktop) {
        persist.directories = [ "/var/lib/upower" ];

        nixos = {
          services.tuned = {
            enable = true;
            settings.dynamic_tuning = true;
            ppdSupport = true;
            ppdSettings.main.default = lib.mkDefault "balanced";
          };
          services.upower.enable = true;
          services.power-profiles-daemon.enable = false;
          services.tlp.enable = false;
        };
      })

      (when ({ hasAspect, ... }: hasAspect den.aspects.role.server) {
        nixos = {
          systemd.sleep.settings.Sleep = {
            AllowSuspend = "no";
            AllowHibernation = "no";
          };
        };
      })
    ];
  };
}
