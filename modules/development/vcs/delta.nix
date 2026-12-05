{
  den.aspects.development.vcs.delta = {
    homeManager = {
      home.sessionVariables.DELTA_PAGER = "less -R";

      programs.delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          line-numbers = true;
          side-by-side = true;
          navigate = true;
        };
      };
    };
  };
}
