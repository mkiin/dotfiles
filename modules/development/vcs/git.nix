{
  den.aspects.development.vcs.git = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.git ];
      };

    homeManager =
      { pkgs, user, ... }:
      {
        home.packages = [ pkgs.ghq ];

        programs.git = {
          enable = true;
          lfs.enable = true;

          settings = {
            user = {
              name = user.userName;
              email = user.email;
            };
            init.defaultBranch = "main";
            core.editor = "nvim";
            ghq.root = "~/ghq";
            push = {
              default = "simple";
              autoSetupRemote = true;
            };
            fetch = {
              prune = true;
              writeCommitGraph = true;
            };
            pull.rebase = true;
            rebase = {
              autoStash = true;
              autoSquash = true;
              updateRefs = true;
            };
            diff = {
              algorithm = "histogram";
              colorMoved = "default";
              mnemonicPrefix = true;
              renames = true;
            };
            merge.conflictStyle = "zdiff3";
            branch.sort = "-committerdate";
            tag.sort = "version:refname";
            log.date = "iso";
            rerere = {
              enabled = true;
              autoupdate = true;
            };
            help.autocorrect = "prompt";
            commit.verbose = true;
          };

          ignores = [
            ".DS_Store"
            ".direnv"
            ".env"
            ".venv"
            "*.swp"
            "*~"
            "__pycache__/"
            ".pytest_cache/"
            "node_modules"
            "**/.claude/settings.local.json"
            "**/.claude/worktrees"
            "**/CLAUDE.local.md"
          ];
        };
      };

    signing = {
      homeManager =
        { config, host, ... }:
        {
          programs.git.signing = {
            format = "ssh";
            signByDefault = true;
            key = "${config.home.homeDirectory}/.ssh/${host.name}.pub";
          };
        };
    };
  };
}
