{
  inputs,
  den,
  lib,
  ...
}:
let
  inherit (den.lib.policy) pipe;
in
{
  imports = [
    inputs.den.flakeModule
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
  ];

  systems = [ "x86_64-linux" ];

  # Entity schemas replace legacy vars/ and _module.args.hostVars.
  den.schema.host = {
    options = {
      diskDevice = lib.mkOption {
        type = lib.types.str;
        description = "Target disk path under /dev/disk/by-id/ for the zroot ZFS pool.";
      };
      primaryOutput = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Primary display output name (e.g. DP-2) for greeter, Noctalia, and Sunshine.";
      };
      keyboardLayout = lib.mkOption {
        type = lib.types.str;
        default = "us";
        description = "XKB / console keyboard layout.";
      };
      sshPublicKey = lib.mkOption {
        type = lib.types.str;
        description = "Host SSH ed25519 public key used as nix-secrets recipient.";
      };
    };

    config.includes = [
      den.batteries.hostname
      (den.batteries.import-tree.provides.host ../hosts)
      den.policies.broadcast-service-endpoints
      {
        nixos.system.stateVersion = "27.05";
      }
    ];
  };

  den.schema.user = {
    options = {
      email = lib.mkOption {
        type = lib.types.str;
        default = "blckcaties@gmail.com";
        description = "Primary email address for Git and Bitwarden/rbw.";
      };
      dotfilesDir = lib.mkOption {
        type = lib.types.str;
        default = "ghq/github.com/mkiin/dotfiles";
        description = "Relative path to the dotfiles checkout from the user home directory.";
      };
    };

    config = {
      classes = lib.mkDefault [
        "user"
        "homeManager"
      ];

      includes = [
        den.batteries.define-user
        den.batteries.host-aspects
        {
          homeManager.home.stateVersion = "27.05";
        }
      ];
    };
  };

  den.schema.hm-host.includes = [
    {
      nixos.home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "hm-backup";
      };
    }
  ];

  # Shared quirks for decoupled cross-aspect data flow.
  den.quirks = {
    firewall.description = "Firewall rules and ports contributed by aspects";
    tailscale-serve.description = "Local HTTP endpoints exposed via Tailscale Serve";
    service-endpoints.description = "Cross-host service endpoints published by servers";
    persist.description = "System paths persisted across ephemeral root reboots";
    secrets.description = "nix-secrets entries declared by aspects";
    editor-lsp.description = "Language servers, formatters, and editor env contributed by lang aspects";
    noctalia-templates.description = "Noctalia theme template IDs requested by themed aspects";
  };

  # Broadcast server-published service endpoints across all hosts and users.
  den.policies.broadcast-service-endpoints =
    { host, ... }:
    [
      (pipe.from "service-endpoints" [
        (pipe.broadcast ({ host, ... }: true))
        (pipe.broadcast ({ user, ... }: true))
      ])
    ];
}
