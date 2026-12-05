{ lib, ... }:
{
  den.aspects.services.nextcloud.client = {
    secrets = [
      {
        name = "nextcloud";
        recipients = [ "desktops" ];
        mode = "0400";
        userOwned = true;
      }
    ];

    homeManager =
      {
        config,
        osConfig,
        service-endpoints,
        ...
      }:
      let
        endpoint = lib.findFirst (
          e: e.service == "nextcloud"
        ) (throw "nextcloud endpoint not published") service-endpoints;
      in
      {
        programs.rclone = {
          enable = true;
          remotes.nextcloud = {
            config = {
              type = "webdav";
              vendor = "nextcloud";
              url = "https://${endpoint.domain}/remote.php/dav/files/${config.home.username}/";
              user = config.home.username;
            };
            secrets.pass = osConfig.security.nix-secrets.secrets.nextcloud.path;
          };
        };
      };
  };
}
