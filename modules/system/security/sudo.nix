{ den, lib, ... }:
let
  inherit (den.lib.policy) when;
in
{
  den.aspects.system.security.sudo = {
    nixos = {
      security.sudo-rs = {
        enable = true;
        wheelNeedsPassword = true;
      };
    };

    includes = [
      (when ({ hasAspect, ... }: hasAspect den.aspects.role.desktop) {
        nixos =
          { host, ... }:
          {
            security.sudo-rs.extraRules = [
              {
                users = builtins.attrNames host.users;
                commands = [
                  {
                    command = "/run/current-system/sw/bin/nixos-rebuild";
                    options = [ "NOPASSWD" ];
                  }
                ];
              }
            ];
          };
      })

      (when ({ hasAspect, ... }: hasAspect den.aspects.role.server) {
        nixos = {
          security.sudo-rs.wheelNeedsPassword = lib.mkForce true;
          # Nix trusted users have root-equivalent access, bypassing the sudo boundary.
          nix.settings.trusted-users = lib.mkForce [ "root" ];
        };
      })
    ];
  };
}
