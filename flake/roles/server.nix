{ den, ... }:
let
  inherit (den.aspects) system;
in
{
  den.aspects.role.server.includes = [
    system.maintenance.journal
    system.hardware.smart
    system.networking.tailscale.serve
  ];
}
