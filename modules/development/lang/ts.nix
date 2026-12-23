{ inputs, ... }:
let
  vitePlus =
    pkgs:
    import ./_ts/vite-plus.nix {
      inherit pkgs;
      upstream = inputs.nix-vite-plus.packages.${pkgs.stdenv.hostPlatform.system}.vp;
    };
in
{
  den.aspects.development.lang.ts = {
    editor-lsp =
      { pkgs, ... }:
      let
        tsrs = pkgs.callPackage ./_ts/tsrs.nix { };
        vp = vitePlus pkgs;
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
          vp
          pkgs.package-version-server
        ];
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
                path = "${vp}/bin/vp";
                arguments = [
                  "lint"
                  "--lsp"
                ];
              };
              initialization_options.settings = {
                run = "onType";
                fixKind = "safe_fix";
                disableNestedConfig = false;
                unusedDisableDirectives = "deny";
              };
            };
            oxfmt.binary = {
              path = "${vp}/bin/vp";
              arguments = [
                "fmt"
                "--lsp"
              ];
            };
          };
        };
      };

    homeManager =
      { config, pkgs, ... }:
      let
        tsrs = pkgs.callPackage ./_ts/tsrs.nix { };
        vp = vitePlus pkgs;
      in
      {
        home.packages = [
          pkgs.nodejs-slim_24
          pkgs.pnpm
          tsrs
          vp
          pkgs.package-version-server
        ];

        # Keep pnpm from installing a project-specific runtime.
        home.sessionVariables.pnpm_config_runtime = "false";

        home.sessionVariables.VP_ENV_FORBIDDEN = "1";

        xdg.configFile."vite-plus/config.json".text = builtins.toJSON {
          nodeShimMode = "system_first";
          packageManagerShimModes = {
            npm = "system_first";
            pnpm = "system_first";
            yarn = "system_first";
            bun = "system_first";
          };
        };

        programs.bun.enable = true;

        home.file.".npmrc".text = ''
          prefix=${config.home.homeDirectory}/.npm
          min-release-age=2
          engine-strict=true
          use-pnpm=true
        '';

        xdg.configFile."pnpm/config.yaml".text = ''
          minimumReleaseAge: 2800
          pmOnFail: ignore
        '';
      };
  };
}
