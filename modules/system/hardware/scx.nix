let
  useScxMode =
    mode:
    { config, ... }:
    {
      services.scx-loader = {
        enable = true;
        config = {
          default_sched = "scx_lavd";
          default_mode = mode;
        };
      };

      systemd.services.scx_loader.restartTriggers = [
        config.environment.etc."scx_loader.toml".source
      ];
    };
in
{
  den.aspects.system.hardware.scx = {
    nixos = useScxMode "Auto";
    gaming.nixos = useScxMode "Gaming";
    server.nixos = useScxMode "Server";
  };
}
