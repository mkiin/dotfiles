{
  den.aspects.development.shell.atuin = {
    homeManager = {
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
    };
  };
}
