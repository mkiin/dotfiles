{
  den.aspects.desktop.apps.ghostty = {
    noctalia-templates.builtin = [ "ghostty" ];

    nixos =
      { pkgs, ... }:
      {
        xdg.terminal-exec = {
          enable = true;
          package = pkgs.xdg-terminal-exec;
          settings.default = [ "com.mitchellh.ghostty.desktop" ];
        };
      };

    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        home.sessionVariables.TERMINAL = "ghostty";

        programs.ghostty = {
          enable = true;
          package = pkgs.ghostty;
          installBatSyntax = true;

          settings = {
            font-family = [
              "JetBrainsMono Nerd Font "
              "UDEV Gothic NF"
            ];
            font-size = 14;
            theme = "noctalia";
            app-notifications = "no-config-reload";

            cursor-style = "block";
            cursor-style-blink = true;
            cursor-opacity = 1;
            cursor-click-to-move = false;
            mouse-hide-while-typing = true;

            window-decoration = "none";
            window-padding-balance = "equal";
            window-padding-color = "background";
            window-padding-x = 12;
            window-padding-y = 12;
            window-theme = "ghostty";
            window-show-tab-bar = "never";
            window-new-tab-position = "end";

            background-opacity = 0.9;
            background-opacity-cells = true;
            background-blur = true;

            scrollback-limit = 20000;
            unfocused-split-opacity = 1;
            confirm-close-surface = false;
            clipboard-paste-protection = false;

            shell-integration = "detect";
            shell-integration-features = "no-cursor";

            notify-on-command-finish = "unfocused";
            notify-on-command-finish-action = "no-bell,notify";
            notify-on-command-finish-after = "10s";

            keybind = [
              "ctrl+shift+s=new_split:auto"
              "ctrl+shift+k=goto_split:up"
              "ctrl+shift+j=goto_split:down"
              "ctrl+shift+h=goto_split:left"
              "ctrl+shift+l=goto_split:right"
              "ctrl+alt+h=resize_split:left,20"
              "ctrl+alt+j=resize_split:down,20"
              "ctrl+alt+k=resize_split:up,20"
              "ctrl+alt+l=resize_split:right,20"
              "ctrl+shift+z=toggle_split_zoom"
              "ctrl+shift+t=new_tab"
              "ctrl+shift+left=previous_tab"
              "ctrl+shift+right=next_tab"
              "ctrl+shift+m=close_surface"
              "ctrl+shift+q=close_tab"
              "ctrl+shift+[=jump_to_prompt:-1"
              "ctrl+shift+]=jump_to_prompt:1"
              "f11=toggle_fullscreen"
            ];
          };
        };

        home.activation.initGhosttyNoctaliaTheme =
          lib.hm.dag.entryBetween [ "onFilesChange" ] [ "linkGeneration" ]
            ''
              theme="${config.xdg.configHome}/ghostty/themes/noctalia"

              if [[ ! -e "$theme" && ! -L "$theme" ]]; then
                run ${pkgs.coreutils}/bin/install -Dm644 \
                  ${./_ghostty/fallback} "$theme"
              fi
            '';
      };
  };
}
