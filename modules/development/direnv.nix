{
  den.aspects.development.direnv = {
    homeManager = {
      programs.direnv = {
        enable = true;
        nix-direnv.enable = true;
        enableZshIntegration = true;
        enableBashIntegration = true;
        enableNushellIntegration = true;
      };

      xdg.configFile."direnv/direnv.toml".text = ''
        [global]
        hide_env_diff = true
        log_format = "-"
      '';
    };
  };
}
