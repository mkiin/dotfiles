{
  den.aspects.development.shell.ripgrep = {
    homeManager = {
      programs.ripgrep = {
        enable = true;
        arguments = [
          "--smart-case"
          "--hidden"
          "--glob=!.git/*"
        ];
      };
    };
  };
}
