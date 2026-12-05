{
  den.aspects.development.lang.cpp = {
    editor-lsp =
      { pkgs, ... }:
      {
        packages = [ pkgs.clang-tools ];
        zed = {
          languages = {
            C = {
              formatter.language_server.name = "clangd";
              language_servers = [ "clangd" ];
            };
            "C++" = {
              formatter.language_server.name = "clangd";
              language_servers = [ "clangd" ];
            };
          };
          lsp.clangd.binary.path = "${pkgs.clang-tools}/bin/clangd";
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          gcc
          clang-tools
        ];
      };
  };
}
