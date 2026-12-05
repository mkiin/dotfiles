{
  den,
  inputs,
  lib,
  ...
}:
let
  hosts = den.hosts.x86_64-linux;
in
{
  den.aspects.system.security.secrets = {
    nixos =
      { host, secrets, ... }:
      let
        primaryUser = builtins.head (builtins.attrNames host.users);
        secretAttrs = lib.listToAttrs (
          map (
            s:
            lib.nameValuePair s.name (
              (removeAttrs s [
                "name"
                "userOwned"
              ])
              // lib.optionalAttrs (s.userOwned or false) { owner = primaryUser; }
            )
          ) secrets
        );
      in
      {
        imports = [ inputs.nix-secrets.nixosModules.default ];

        security.nix-secrets = {
          enable = true;
          storage = ../../../secrets;
          identityPaths = [
            (
              if host.hasAspect den.aspects.system.storage.impermanence then
                "/persist/etc/ssh/ssh_host_ed25519_key"
              else
                "/etc/ssh/ssh_host_ed25519_key"
            )
          ];

          recipientAliases = (lib.mapAttrs (_: h: h.sshPublicKey) hosts) // {
            recovery = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEmdC+56O3lS7zmfQXEfFYNbBlQ6GpnxZlC+M6z6SCer";
            desktops = [
              "yui"
              "yukino"
              "recovery"
            ];
            servers = [ "iroha" ];
          };

          secrets = secretAttrs;
        };
      };
  };
}
