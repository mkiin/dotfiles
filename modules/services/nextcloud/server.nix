let
  domain = "nextcloud.tailb6cf85.ts.net";
  port = 8080;
in
{
  den.aspects.services.nextcloud.server = {
    persist.directories = [
      "/var/lib/nextcloud"
      "/var/lib/postgresql"
      "/var/lib/redis-nextcloud"
    ];

    tailscale-serve = [
      {
        name = "nextcloud";
        target = "http://127.0.0.1:${toString port}";
      }
    ];

    service-endpoints = [
      {
        service = "nextcloud";
        inherit domain;
      }
    ];

    nixos =
      { pkgs, ... }:
      {
        services.nextcloud = {
          enable = true;
          hostName = domain;
          package = pkgs.nextcloud35;
          https = true;
          config.dbtype = "pgsql";
          database.createLocally = true;
          configureRedis = true;
          settings = {
            trusted_proxies = [ "127.0.0.1" ];
            "overwrite.cli.url" = "https://${domain}";
          };
        };

        services.nginx.virtualHosts.${domain} = {
          listen = [
            {
              addr = "127.0.0.1";
              port = port;
            }
          ];
          # Keep Nginx redirects relative to the HTTPS URL served by Tailscale.
          extraConfig = "absolute_redirect off;";
        };
      };
  };
}
