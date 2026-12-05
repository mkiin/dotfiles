{
  den.aspects.development.lang.nix = {
    editor-lsp =
      { pkgs, ... }:
      {
        packages = [
          pkgs.nixd
          pkgs.nixfmt
        ];
        zed = {
          extensions = [ "nix" ];
          languages.Nix = {
            formatter.external = {
              command = "nixfmt";
              arguments = [ ];
            };
            language_servers = [ "nixd" ];
          };
          lsp.nixd.binary.path = "${pkgs.nixd}/bin/nixd";
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          nixd
          nixfmt
          statix
        ];
      };
  };
}
