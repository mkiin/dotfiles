{
  den.aspects.development.lang.python = {
    editor-lsp =
      { pkgs, ... }:
      {
        packages = [
          pkgs.ruff
          pkgs.ty
        ];
        zed = {
          languages.Python = {
            formatter.language_server.name = "ruff";
            language_servers = [
              "ty"
              "ruff"
            ];
          };
          lsp = {
            ty.binary = {
              path = "${pkgs.ty}/bin/ty";
              arguments = [ "server" ];
            };
            ruff.binary = {
              path = "${pkgs.ruff}/bin/ruff";
              arguments = [ "server" ];
            };
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          ruff
          ty
        ];

        programs.uv.enable = true;

        xdg.configFile."pip/pip.conf".text = ''
          [global]
          index-url = https://ftp.jaist.ac.jp/pub/PyPI/simple/
          trusted-host = ftp.jaist.ac.jp
        '';

        xdg.configFile."uv/uv.toml".text = ''
          [[index]]
          url = "https://ftp.jaist.ac.jp/pub/PyPI/simple/"
          default = true

          [[index]]
          url = "https://pypi.org/simple/"

          [[index]]
          name = "pytorch"
          url = "https://download.pytorch.org/whl/cu128"
        '';
      };
  };
}
