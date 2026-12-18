{ lib, ... }:
{
  den.aspects.desktop.shell.noctalia = {
    homeManager =
      {
        host,
        user,
        noctalia-templates,
        service-endpoints,
        ...
      }:
      let
        builtinIds = lib.unique (lib.concatMap (e: e.builtin or [ ]) noctalia-templates);
        communityIds = lib.unique (lib.concatMap (e: e.community or [ ]) noctalia-templates);
        vaultwardenEndpoint = lib.findFirst (
          e: e.service == "vaultwarden"
        ) (throw "vaultwarden endpoint not published") service-endpoints;
      in
      {
        imports = [
          ./_noctalia/bar.nix
          ./_noctalia/desktop.nix
          ./_noctalia/lockscreen.nix
          ./_noctalia/shell.nix
        ];

        _module.args = {
          inherit (host) primaryOutput;
          inherit (user) dotfilesDir;
          noctaliaWidgetLayout = import ./_noctalia/widget-layout.nix {
            inherit lib;
            inherit (host) primaryOutput;
          };
        };

        programs.noctalia = {
          enable = true;
          systemd.enable = false;

          settings = {
            idle.behavior = {
              lock = {
                enabled = true;
                timeout = 900;
                action = "lock";
              };
              screen-off = {
                enabled = true;
                timeout = 1800;
                action = "screen_off";
              };
              suspend = {
                enabled = true;
                timeout = 3600;
                action = "lock_and_suspend";
              };
            };

            osd = {
              position = "top_right";
              kinds = {
                volume = false;
                volume_output = false;
                volume_input = false;
                dnd = false;
                keyboard_layout = false;
                media = false;
                keyboard_backlight = false;
              };
            };

            dock = {
              enabled = false;
              layer = "overlay";
            };

            hooks.wallpaper_changed = [ "noctalia msg templates-apply" ];

            weather = {
              enabled = true;
              refresh_minutes = 15;
              unit = "celsius";
            };

            location = {
              auto_locate = false;
              address = "Sapporo, Hokkaido, Japan";
            };

            theme = {
              source = "community";
              community_palette = "Rose Pine Moon Alt";
              templates = {
                enable_builtin_templates = true;
                enable_community_templates = true;
                builtin_ids = builtinIds;
                community_ids = communityIds;
              };
            };

            plugins = {
              enabled = [
                "noctalia/bitwarden"
                "tranzem/media-lyrics"
              ];
              auto_update = "all";
              source = [
                {
                  name = "official";
                  kind = "git";
                  location = "https://github.com/noctalia-dev/official-plugins";
                  enabled = true;
                }
                {
                  name = "community";
                  kind = "git";
                  location = "https://github.com/noctalia-dev/community-plugins";
                  enabled = true;
                }
              ];
            };

            plugin_settings."noctalia/bitwarden" = {
              server_url = "https://${vaultwardenEndpoint.domain}";
              vault_timeout = "custom";
              vault_timeout_custom_minutes = 15;
              clear_clipboard_seconds = 30;
            };
          };
        };
      };
  };
}
