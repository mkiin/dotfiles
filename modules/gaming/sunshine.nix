{ lib, ... }:
{
  den.aspects.gaming.sunshine = {
    host = {
      firewall.interfaces.tailscale0 = {
        tcpPorts = [
          47984
          47989
          48010
        ];
        udpPorts = [
          47998
          47999
          48000
          48002
          48010
        ];
      };

      nixos =
        { host, ... }:
        {
          services.sunshine = {
            enable = true;
            autoStart = true;
            openFirewall = false;
            settings = {
              capture = "wlr";
              origin_web_ui_allowed = "pc";
              output_name = lib.mkIf (host.primaryOutput != null) (lib.mkDefault host.primaryOutput);
            };
          };
        };
    };

    client = {
      homeManager =
        { pkgs, ... }:
        {
          home.packages = [ pkgs.moonlight-qt ];
        };
    };
  };
}
