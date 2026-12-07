{
  den.aspects.development.shell.fzf = {
    homeManager = {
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
    };
  };
}
