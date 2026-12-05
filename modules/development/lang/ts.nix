{
  den.aspects.development.lang.ts = {
    editor-lsp =
      { pkgs, ... }:
      let
        tsrs = pkgs.callPackage ./_ts/tsrs.nix { };
        oxcLanguage = {
          formatter.language_server.name = "oxfmt";
          language_servers = [
            "typescript-ls"
            "oxlint"
            "oxfmt"
          ];
        };
      in
      {
        packages = [
          tsrs
          pkgs.oxlint
          pkgs.oxfmt
          pkgs.package-version-server
        ];
        env.OXLINT_TSGOLINT_PATH = "${tsrs}/bin/tsrs-lint";
        zed = {
          extensions = [
            "oxc"
            "tsgo"
          ];
          languages = {
            TypeScript = oxcLanguage;
            TSX = oxcLanguage;
            JavaScript = oxcLanguage;
            JSX = oxcLanguage;
            JSON.formatter.language_server.name = "oxfmt";
            JSONC.formatter.language_server.name = "oxfmt";
          };
          lsp = {
            "typescript-ls".binary = {
              path = "${tsrs}/bin/tsrs";
              arguments = [
                "--lsp"
                "--stdio"
              ];
            };
            oxlint = {
              binary = {
                path = "${pkgs.oxlint}/bin/oxlint";
                arguments = [ "--lsp" ];
                env.OXLINT_TSGOLINT_PATH = "${tsrs}/bin/tsrs-lint";
              };
              initialization_options.settings = {
                run = "onType";
                fixKind = "safe_fix";
                disableNestedConfig = false;
                unusedDisableDirectives = "deny";
              };
            };
            oxfmt.binary = {
              path = "${pkgs.oxfmt}/bin/oxfmt";
              arguments = [ "--lsp" ];
            };
          };
        };
      };

    homeManager =
      { config, pkgs, ... }:
      let
        tsrs = pkgs.callPackage ./_ts/tsrs.nix { };
      in
      {
        home.packages = with pkgs; [
          nodejs-slim_24
          pnpm
          typescript
          tsrs
          oxlint
          oxfmt
          package-version-server
        ];

        home.sessionVariables.OXLINT_TSGOLINT_PATH = "${tsrs}/bin/tsrs-lint";

        programs.bun.enable = true;

        home.file.".npmrc".text = ''
          prefix=${config.home.homeDirectory}/.npm
          min-release-age=2
          engine-strict=true
          use-pnpm=true
        '';

        xdg.configFile."pnpm/config.yaml".text = ''
          minimumReleaseAge: 2800
        '';
      };
  };
}
