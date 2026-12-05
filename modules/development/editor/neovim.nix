{
  inputs,
  lib,
  ...
}:
{
  den.aspects.development.editor.neovim = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.neovim ];
        environment.variables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
          SUDO_EDITOR = "nvim --clean";
        };
      };

    homeManager =
      {
        config,
        editor-lsp,
        pkgs,
        user,
        ...
      }:
      let
        nvim = config.programs.nvimx;
        luaLibrary = pkgs.symlinkJoin {
          name = "neovim-lua-library";
          paths = map (path: "${path}/lua") (
            [
              "${nvim.package}/share/nvim/runtime"
              "${nvim.env.farm}/lazy.nvim"
            ]
            ++ lib.attrValues nvim.env.pluginDrvs
          );
        };
        lspPackages = lib.unique (lib.concatMap (e: e.packages) editor-lsp);
        lspEnv = lib.foldl' (acc: e: acc // (e.env or { })) { } editor-lsp;
        lspEnvWrapperArgs = lib.concatLists (
          lib.mapAttrsToList (k: v: [
            "--set-default"
            k
            v
          ]) lspEnv
        );
      in
      {
        imports = [ inputs.nvimx.homeModules.nvimx ];

        xdg.dataFile."nvim/lua-library".source = luaLibrary;

        xdg.mimeApps.defaultApplications."text/plain" = [ "nvim.desktop" ];

        home.packages = [ pkgs.tree-sitter ];

        home.sessionVariables = {
          EDITOR = "nvim";
          VISUAL = "nvim";
        };

        programs.nvimx = {
          enable = true;
          configDir = ./_neovim;
          lockDir = ./_neovim/nvimx-lock;
          extraWrapperArgs = [
            "--set"
            "NVIM_CONFIG_SOURCE"
            "${config.home.homeDirectory}/${user.dotfilesDir}/modules/development/editor/_neovim"
          ]
          ++ lspEnvWrapperArgs;
          extraPackages = [
            pkgs.git
            pkgs.ripgrep
            pkgs.fd
          ]
          ++ lspPackages;

          lock = {
            projectDir = "${config.home.homeDirectory}/${user.dotfilesDir}";
            configDirRelative = "modules/development/editor/_neovim";
            lockDirRelative = "modules/development/editor/_neovim/nvimx-lock";
          };
        };
      };
  };
}
