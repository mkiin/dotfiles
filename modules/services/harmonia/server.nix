let
  name = "harmonia";
  bind = "127.0.0.1:5000";
in
{
  den.aspects.services.harmonia.server = {
    secrets = [
      {
        name = "harmonia-signing-key";
        recipients = [
          "servers"
          "recovery"
        ];
        mode = "0400";
      }
    ];

    tailscale-serve = [
      {
        inherit name;
        target = "http://${bind}";
      }
    ];

    service-endpoints = [
      {
        service = name;
        domain = "${name}.tailb6cf85.ts.net";
        publicKey = "harmonia.tailb6cf85.ts.net-1:Z4WpN6fFO+Mji3TjKehNoUGFQNVxYSr6PPF/L6Uookk=";
      }
    ];

    nixos =
      { config, lib, ... }:
      let
        secrets = config.security.nix-secrets;
        activation = lib.optional (secrets.activate.method == "systemd") "nix-secrets-activate.service";
      in
      {
        services.harmonia.cache = {
          enable = true;
          signKeyPaths = [ secrets.secrets.harmonia-signing-key.path ];
          settings = {
            inherit bind;
            priority = 10;
          };
        };

        systemd.services.harmonia = {
          requires = activation;
          after = activation;
          restartTriggers = [ ../../../secrets/harmonia-signing-key.enc ];
        };
      };
  };
}
