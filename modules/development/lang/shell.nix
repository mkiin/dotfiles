{
  den.aspects.development.lang.shell = {
    editor-lsp =
      { pkgs, ... }:
      {
        packages = [
          pkgs.bash-language-server
          pkgs.shellcheck
          pkgs.shfmt
        ];
        zed = {
          languages."Shell Script" = {
            formatter.external = {
              command = "shfmt";
              arguments = [
                "--filename"
                "{buffer_path}"
              ];
            };
            language_servers = [ "bash-language-server" ];
          };
          lsp.bash-language-server.binary = {
            path = "${pkgs.bash-language-server}/bin/bash-language-server";
            arguments = [ "start" ];
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          bash-language-server
          shellcheck
          shfmt
        ];
      };
  };
}
