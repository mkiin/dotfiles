{ lib, ... }:
let
  githubAppId = 6081175;
  githubLogin = "mkiin";
  cacheRoots = "/nix/var/nix/gcroots/dotfiles-ci";

  repos = {
    dotfiles = {
      url = "https://github.com/mkiin/dotfiles";
      count = 2;
    };
  };
in
{
  den.aspects.services.github-runner = {
    secrets = [
      {
        name = "github-runner-app-key";
        recipients = [
          "servers"
          "recovery"
        ];
        mode = "0400";
      }
    ];

    nixos =
      { config, pkgs, ... }:
      {
        nix.settings = {
          min-free = 20 * 1024 * 1024 * 1024;
          max-free = 60 * 1024 * 1024 * 1024;
        };

        users.groups.dotfiles-cache = { };
        systemd.tmpfiles.rules = [ "d ${cacheRoots} 2770 root dotfiles-cache -" ];

        services.github-runners = lib.mapAttrs' (
          repoName: repoCfg:
          let
            runnerName = "iroha-${repoName}";
          in
          lib.nameValuePair runnerName {
            enable = true;
            inherit (repoCfg) url;
            name = runnerName;
            count = repoCfg.count or 1;

            githubApp = {
              id = githubAppId;
              login = githubLogin;
              privateKeyFile = config.security.nix-secrets.secrets.github-runner-app-key.path;
            };

            ephemeral = true;
            replace = true;

            extraEnvironment.HARMONIA_GC_ROOTS = cacheRoots;
            serviceOverrides = {
              SupplementaryGroups = [ "dotfiles-cache" ];
              ReadWritePaths = [ cacheRoots ];
            };

            extraLabels = [
              "nixos"
              "iroha"
            ]
            ++ (repoCfg.extraLabels or [ ]);

            extraPackages =
              (with pkgs; [
                cachix
                curl
                jq
                gh
              ])
              ++ (if repoCfg ? extraPackages then repoCfg.extraPackages pkgs else [ ]);
          }
        ) repos;
      };
  };
}
