{ lib, ... }:
{
  den.aspects.services.vaultwarden.client = {
    homeManager =
      {
        pkgs,
        service-endpoints,
        user,
        ...
      }:
      let
        endpoint = lib.findFirst (
          e: e.service == "vaultwarden"
        ) (throw "vaultwarden endpoint not published") service-endpoints;
      in
      {
        programs.rbw = {
          enable = true;
          settings = {
            base_url = "https://${endpoint.domain}";
            email = user.email;
            pinentry = pkgs.pinentry-curses;
          };
        };

        home.packages = [ pkgs.bitwarden-cli ];
      };
  };
}
