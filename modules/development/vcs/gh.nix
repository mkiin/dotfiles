{
  den.aspects.development.vcs.gh = {
    homeManager =
      { pkgs, ... }:
      {
        programs.gh = {
          enable = true;
          extensions = [ pkgs.gh-actions-lock ];
        };
      };
  };
}
