{
  den.aspects.system.compat = {
    nixos =
      { pkgs, ... }:
      let
        base = pkgs.appimageTools.defaultFhsEnvArgs;
        fhs = pkgs.buildFHSEnv (
          base
          // {
            name = "fhs";
            targetPkgs =
              p:
              (base.targetPkgs p)
              ++ [
                p.pkg-config
              ];
            profile = ''
              export FHS=1
            '';
            runScript = "bash";
          }
        );
      in
      {
        environment.systemPackages = [ fhs ];

        programs.appimage = {
          enable = true;
          binfmt = true;
        };

        programs.nix-ld = {
          enable = true;
          libraries = [ pkgs.stdenv.cc.cc ];
        };
      };
  };
}
