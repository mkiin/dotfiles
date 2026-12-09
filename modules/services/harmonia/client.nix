{ lib, ... }:
{
  den.aspects.services.harmonia.client.nixos =
    { service-endpoints, ... }:
    let
      endpoint = lib.findFirst (
        e: e.service == "harmonia"
      ) (throw "harmonia endpoint not published") service-endpoints;
    in
    {
      nix.settings = {
        extra-substituters = [ "https://${endpoint.domain}" ];
        extra-trusted-public-keys = [ endpoint.publicKey ];
      };
    };
}
