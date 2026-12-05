{
  den.aspects.development.lang.lua = {
    editor-lsp =
      { pkgs, ... }:
      {
        packages = [
          pkgs.lua-language-server
          pkgs.luau-lsp
          pkgs.stylua
        ];
        zed = {
          extensions = [
            "lua"
            "luau"
          ];
          languages = {
            Lua = {
              formatter.external = {
                command = "stylua";
                arguments = [
                  "--stdin-filepath"
                  "{buffer_path}"
                  "-"
                ];
              };
              language_servers = [ "lua-language-server" ];
            };
            Luau = {
              formatter.external = {
                command = "stylua";
                arguments = [
                  "--stdin-filepath"
                  "{buffer_path}"
                  "-"
                ];
              };
              language_servers = [ "luau-lsp" ];
            };
          };
          lsp = {
            lua-language-server.binary.path = "${pkgs.lua-language-server}/bin/lua-language-server";
            luau-lsp.settings.binary.path = "${pkgs.luau-lsp}/bin/luau-lsp";
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          lua-language-server
          stylua
          luau-lsp
        ];
      };
  };
}
