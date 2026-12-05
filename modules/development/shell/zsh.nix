{ den, ... }:
{
  den.aspects.development.shell.zsh = {
    noctalia-templates.builtin = [ "btop" ];

    includes = [
      (den.batteries.user-shell "zsh")
    ];

    nixos =
      { pkgs, ... }:
      {
        environment.shells = [ pkgs.zsh ];
        environment.systemPackages = [ pkgs.btop ];
      };

    homeManager =
      {
        config,
        host,
        pkgs,
        ...
      }:
      {
        xdg.configFile."zsh/function.zsh".source = ./_zsh/function.zsh;

        programs.zsh = {
          enable = true;
          defaultKeymap = "emacs";
          autocd = true;
          enableCompletion = true;
          dotDir = "${config.xdg.configHome}/zsh";

          history = {
            size = 100000;
            save = 100000;
            path = "${config.xdg.dataHome}/zsh/history";
            extended = true;
            share = true;
            ignoreDups = true;
            ignoreSpace = true;
            append = true;
          };

          setOptions = [
            "EXTENDED_HISTORY"
            "RM_STAR_WAIT"
            "AUTO_PUSHD"
            "HIST_REDUCE_BLANKS"
            "PUSHD_IGNORE_DUPS"
          ];

          autosuggestion.enable = true;

          zsh-abbr = {
            enable = true;
            abbreviations = {
              ".." = "cd ..";
              "..." = "cd ../..";
              "...." = "cd ../../..";

              gs = "git status";
              ga = "git add";
              gc = "git commit";
              gp = "git push";
              gl = "git log --oneline --graph";
              gd = "git diff";
              gco = "git checkout";
              gb = "git branch";

              clr = "clear";
              src = "source $ZDOTDIR/.zshrc";
              lg = "lazygit";
              ff = "fastfetch";
              pn = "pnpm";
              nk = "systemctl --user stop nikke.service";
              vim = "nvim";
              zd = "zeditor";

              agyx = "agy --dangerously-skip-permissions";

              cod = "codex";
              coda = "codex --full-auto";
              codx = "codex --dangerously-bypass-approvals-and-sandbox";

              op = "opencode";
            };
          };

          initContent = ''
            zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
            zstyle ':completion:*' menu select

            source "${config.xdg.configHome}/zsh/function.zsh"
            export USER_ID=$(id -u)
            export GROUP_ID=$(id -g)
          '';
        };

        programs.starship = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;
          enableNushellIntegration = true;

          settings = {
            "$schema" = "https://starship.rs/config-schema.json";
            format = "$directory$git_branch$git_status$character";
            add_newline = false;
            directory.truncation_length = 3;
            git_branch.format = "[$symbol$branch]($style) ";
            character = {
              success_symbol = "[➜](bold green)";
              error_symbol = "[➜](bold red)";
            };
          };
        };

        programs.bat = {
          enable = true;
          config = {
            pager = "less -FR";
            style = "numbers,changes,header";
          };
          extraPackages = with pkgs.bat-extras; [
            batgrep
            batman
          ];
        };

        programs.eza = {
          enable = true;
          enableZshIntegration = true;
          enableNushellIntegration = false;
          git = true;
          icons = "auto";
        };

        programs.zoxide = {
          enable = true;
          enableZshIntegration = true;
          options = [ "--cmd cd" ];
        };

        programs.fzf = {
          enable = true;
          enableZshIntegration = true;
          defaultCommand = "fd --type f --hidden --follow --exclude .git";
          historyWidget.command = "";

          fileWidget.zsh = {
            command = "fd --type f --hidden --follow --exclude .git";
            options = [
              "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
            ];
          };

          changeDirWidget = {
            command = "fd --type d --hidden --follow --exclude .git";
            options = [ "--preview 'eza --tree --level=2 --icons=auto {} | head -200'" ];
          };

          defaultOptions = [
            "--height=40%"
            "--layout=reverse"
            "--border"
            "--preview-border=line"
            "--no-scrollbar"
          ];
        };

        programs.ripgrep = {
          enable = true;
          arguments = [
            "--smart-case"
            "--hidden"
            "--glob=!.git/*"
          ];
        };

        programs.atuin = {
          enable = true;
          enableBashIntegration = true;
          enableZshIntegration = true;

          settings = {
            auto_sync = false;
            search_mode = "fuzzy";
            filter_mode = "global";
            filter_mode_shell_up_key_binding = "directory";
            style = "full";
            inline_height = 14;
            show_help = false;
            show_tabs = false;
            show_numeric_shortcuts = false;
            show_preview = false;
            ui.columns = [
              "time"
              "command"
            ];
            search.filters = [
              "global"
              "directory"
            ];
          };
        };

        programs.fd.enable = true;
        home.packages = [ pkgs.jq ];

        programs.btop = {
          enable = true;
          settings = {
            color_theme = if host.hasAspect den.aspects.desktop.shell.noctalia then "noctalia" else "Default";
            theme_background = false;
            truecolor = true;
            rounded_corners = true;
            terminal_sync = true;
            graph_symbol = "braille";

            shown_boxes = "cpu mem net proc";
            update_ms = 1000;

            cpu_single_graph = true;
            show_gpu_info = "Auto";
            show_coretemp = true;
            show_cpu_watts = true;
            clock_format = "%X";

            mem_graphs = false;
            show_disks = true;
            show_swap = true;

            net_auto = true;
            net_sync = true;

            proc_sorting = "memory";
            proc_mem_bytes = true;
            proc_cpu_graphs = true;
          };
        };
      };
  };
}
