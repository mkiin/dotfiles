{
  den.aspects.development.shell.bat = {
    homeManager =
      { pkgs, ... }:
      {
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
      };
  };
}
