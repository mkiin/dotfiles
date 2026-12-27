{
  perSystem =
    {
      pkgs,
      lib,
      writeNu,
      ...
    }:
    let
      buildSystem = ''
        def build-system [name?: string, --out-link: string = "result", --no-nom] {
          let host = $name | default (sys host | get hostname)
          let target = $".#nixosConfigurations.($host | to json --raw).config.system.build.toplevel"
          let builder = if (is-terminal --stderr) and not $no_nom {
            "${lib.getExe pkgs.nix-output-monitor}"
          } else {
            "nix"
          }

          print $"Building NixOS configuration: ($host)"
          let path = (
            ^$builder build $target --out-link $out_link --print-out-paths --accept-flake-config --print-build-logs --show-trace
            | str trim
          )
          { host: $host, path: $path }
        }
      '';
    in
    {
      apps = {
        build = {
          type = "app";
          program = toString (
            writeNu "nixos-build" ''
              ${buildSystem}

              def main [name?: string, --out-link: string = "result", --no-nom] {
                build-system $name --out-link $out_link --no-nom=$no_nom | ignore
              }
            ''
          );
        };
        remote-switch = {
          type = "app";
          program = toString (
            writeNu "remote-switch" ''
              def main [host: string] {
                exec ${lib.getExe' pkgs.nixos-rebuild-ng "nixos-rebuild"} switch --flake $".#($host)" --target-host $"root@($host)"
              }
            ''
          );
        };

        switch = {
          type = "app";
          program = toString (
            writeNu "nixos-switch" ''
              ${buildSystem}

              def main [name?: string, --no-nom] {
                let system = build-system $name --no-nom=$no_nom
                print $"Switching to NixOS configuration: ($system.host)"
                exec sudo nixos-rebuild switch --store-path $system.path
              }
            ''
          );
        };
      };
    };
}
