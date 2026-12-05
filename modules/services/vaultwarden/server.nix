let
  domain = "vaultwarden.tailb6cf85.ts.net";
  port = 8222;
in
{
  den.aspects.services.vaultwarden.server = {
    persist.directories = [
      "/var/lib/bitwarden_rs"
      "/var/backup/vaultwarden"
    ];

    tailscale-serve = [
      {
        name = "vaultwarden";
        target = "http://127.0.0.1:${toString port}";
      }
    ];

    service-endpoints = [
      {
        service = "vaultwarden";
        inherit domain;
      }
    ];

    nixos = {
      services.vaultwarden = {
        enable = true;
        inherit domain;
        backupDir = "/var/backup/vaultwarden";
        config = {
          ROCKET_ADDRESS = "127.0.0.1";
          ROCKET_PORT = port;
          SIGNUPS_ALLOWED = false;
          INVITATIONS_ALLOWED = false;
        };
      };
    };
  };
}
