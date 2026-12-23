{ pkgs, upstream }:
let
  version = "1.11.1";
  system = pkgs.stdenv.hostPlatform.system;
  binaries = {
    x86_64-linux = {
      platform = "linux-x64-gnu";
      hash = "sha512-I0nO4yYOynNfw+ddmNvpk29YiHqJ0llEhbUhR5V0wnfxbQuiAlkHaNH6/1/twugDxIXBMjxDUZg5SvodKR9X2A==";
    };
    aarch64-linux = {
      platform = "linux-arm64-gnu";
      hash = "sha512-R2sCktVdMpKnumn94rZyh/3/kUS28tW9siaTFw0WboablGXfpMWtFv/S4YNBZ/prK4W/36D4TGQmjLc+Koe64A==";
    };
    aarch64-darwin = {
      platform = "darwin-arm64";
      hash = "sha512-2txqwO585ECuQvX5VEDohmHc3WTcTXyESrMpU+7KFv1qxuwRneskMz5CZf3B4IJGguFeFWkPE2DKB/lvcNVB+A==";
    };
  };
  inherit (binaries.${system}) platform hash;
  name = "vite-plus-cli-${platform}";
  binary = {
    url = "https://registry.npmjs.org/@voidzero-dev/${name}/-/${name}-${version}.tgz";
    inherit hash;
  };
  sources = {
    inherit version;
    platforms.${system} = binary;
    pnpmDepsHash = "sha256-iYAB1aDP8ZUxyAVjNNLhv0yqMKNOgmliGwQCskmQPcg=";
  };

  # Use the pnpm lockfile shipped with the CLI for the matching JS toolchain.
  src = pkgs.runCommand "vite-plus-wrapper-${version}" { } ''
    mkdir -p "$out"
    cp ${upstream.src}/pnpm-workspace.yaml "$out/"
    echo '{"name":"vp-wrapper","private":true,"version":"${version}","dependencies":{"vite-plus":"${version}"}}' > "$out/package.json"
    tar -xzOf ${pkgs.fetchurl binary} package/vp-install-lock.yaml > "$out/pnpm-lock.yaml"
  '';
in
(upstream.override {
  nodejs = pkgs.nodejs-slim_24;

  # nix-vite-plus reads sources.json directly and passes ./wrapper to fetchPnpmDeps.
  lib = pkgs.lib // {
    importJSON = path: if baseNameOf path == "sources.json" then sources else pkgs.lib.importJSON path;
  };
  fetchPnpmDeps = args: pkgs.fetchPnpmDeps (args // { inherit src; });
}).overrideAttrs
  {
    inherit src;
  }
