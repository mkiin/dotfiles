{
  den.aspects.development.shell.jq = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.jq ];
      };
  };
}
