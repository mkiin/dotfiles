{ lib, ... }:
{
  den.aspects.development.editor.zed = {
    noctalia-templates.community = [ "zed" ];

    homeManager =
      { editor-lsp, ... }:
      let
        langExtensions = lib.unique (lib.concatMap (e: e.zed.extensions or [ ]) editor-lsp);
        langSettings = lib.foldl' (acc: e: acc // e.zed.languages) { } editor-lsp;
        lspSettings = lib.foldl' (acc: e: acc // e.zed.lsp) { } editor-lsp;
      in
      {
        imports = [
          ./_zed/ui.nix
          ./_zed/keymaps.nix
          ./_zed/tasks.nix
        ];

        programs.zed-editor = {
          enable = true;
          mutableUserSettings = false;
          mutableUserDebug = false;

          extensions = lib.unique (
            [
              "kanagawa-themes"
              "colored-zed-icons-theme"
              "git-firefly"
              "dockerfile"
              "just"
              "kdl"
              "nu"
              "terraform"
              "toml"
              "windows-batch"
            ]
            ++ langExtensions
          );

          userSettings = {
            format_on_save = "on";
            autosave = "on_focus_change";
            search.regex = false;
            use_smartcase_search = true;
            inlay_hints.show_type_hints = false;

            terminal = {
              default_height = 280;
              shell.with_arguments = {
                program = "zsh";
                args = [ ];
              };
            };

            git.inline_blame.show_commit_summary = true;
            auto_update = false;
            cli_default_open_behavior = "existing_window";
            agent.play_sound_when_agent_done = "when_hidden";

            agent_servers = {
              opencode.type = "registry";
              codex-acp.type = "registry";
            };

            edit_predictions.allow_data_collection = "no";

            telemetry = {
              diagnostics = false;
              metrics = false;
            };

            languages = {
              Rust = {
                hard_tabs = false;
                enable_language_server = false;
              };
            }
            // langSettings;

            lsp = lspSettings;
          };
        };
      };
  };
}
