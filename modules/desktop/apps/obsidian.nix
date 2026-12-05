{
  den.aspects.desktop.apps.obsidian = {
    noctalia-templates.community = [ "obsidian" ];

    homeManager =
      { pkgs, user, ... }:
      let
        obsidianGit = pkgs.fetchzip {
          name = "obsidian-git-2.41.1";
          url = "https://github.com/Vinzent03/obsidian-git/releases/download/2.41.1/obsidian-git-2.41.1.zip";
          hash = "sha256-HmaLo9x4sl2axmfsUKvD0J5QzjYtL7iiiVcMMnQ+q1g=";
          passthru.manifestId = "obsidian-git";
        };
      in
      {
        xdg.mimeApps.defaultApplications."x-scheme-handler/obsidian" = [ "obsidian.desktop" ];

        programs.obsidian = {
          enable = true;

          vaults.main = {
            target = "ghq/github.com/${user.userName}/obsidian-store";

            settings = {
              app = {
                vimMode = true;
                showLineNumber = true;
                readableLineLength = false;
                attachmentFolderPath = "attachments";
                alwaysUpdateLinks = true;
              };

              appearance = {
                baseFontSize = 16;
                interfaceFontFamily = "Noto Sans";
                textFontFamily = "Noto Sans";
                monospaceFontFamily = "JetBrainsMono Nerd Font";
              };

              corePlugins = [
                "file-explorer"
                "global-search"
                "switcher"
                "command-palette"
                "backlink"
                "outgoing-link"
                "page-preview"
                "properties"
                "outline"
                "tag-pane"
                "daily-notes"
                "templates"
                "bookmarks"
                "word-count"
                "file-recovery"
                "canvas"
              ];

              communityPlugins = [
                {
                  pkg = obsidianGit;
                  settings = {
                    autoSaveInterval = 5;
                    autoBackupAfterFileChange = true;
                    differentIntervalCommitAndPush = false;
                    autoPullOnBoot = true;
                    autoPullInterval = 0;
                    autoPushInterval = 0;
                    pullBeforePush = true;
                    disablePush = false;
                    autoCommitMessage = "vault backup: {{date}}";
                    commitDateFormat = "YYYY-MM-DD HH:mm:ss";
                    syncMethod = "merge";
                    mergeStrategy = "none";
                    showStatusBar = true;
                    showBranchStatusBar = true;
                    changedFilesInStatusBar = true;
                    updateSubmodules = false;
                  };
                }
              ];

              hotkeys = { };
              themes = [ ];
              cssSnippets = [ ];
              extraFiles = { };
            };
          };
        };
      };
  };
}
