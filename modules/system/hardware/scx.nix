{
  den.aspects.system.hardware.scx = {
    nixos =
      { config, ... }:
      {
        services.scx-loader = {
          enable = true;
          config = {
            default_sched = "scx_lavd";
            default_mode = "Gaming";
          };
        };

        systemd.services.scx_loader.restartTriggers = [
          config.environment.etc."scx_loader.toml".source
        ];
      };
  };
}
