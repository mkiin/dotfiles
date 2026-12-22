{ mkServiceContainer, ... }:
let
  name = "nextcloud";
  domain = "${name}.tailb6cf85.ts.net";
  port = 8080;
in
{
  den.aspects.services.nextcloud.server =
    mkServiceContainer {
      inherit name;
      stateVersion = "27.05";

      persist = [
        "/var/lib/nextcloud"
        "/var/lib/postgresql"
        "/var/lib/redis-nextcloud"
      ];

      # Never initialize an empty instance over an incomplete migration.
      requiredFiles = guest: [
        "${guest.services.nextcloud.datadir}/config/config.php"
        "${guest.services.postgresql.dataDir}/PG_VERSION"
      ];

      module =
        { pkgs, ... }:
        {
          # Keep ownership stable across ephemeral boots.
          users.users.nextcloud.uid = 10001;
          users.groups.nextcloud.gid = 10001;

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
                inherit port;
              }
            ];
            # Keep Nginx redirects relative to the HTTPS URL served by Tailscale.
            extraConfig = "absolute_redirect off;";
          };
        };
    }
    // {
      tailscale-serve = [
        {
          inherit name;
          target = "http://127.0.0.1:${toString port}";
        }
      ];

      service-endpoints = [
        {
          service = name;
          inherit domain;
        }
      ];
    };
}
