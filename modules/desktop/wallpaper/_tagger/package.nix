{
  lib,
  python312,
  stdenv,
  uv,
  wallpaperDir ? "wallpaper",
  writeShellScriptBin,
  zlib,
}:
let
  runtimeLibraries = lib.makeLibraryPath [
    stdenv.cc.cc.lib
    zlib
  ];
in
writeShellScriptBin "wallpaper-tagger" ''
  export WALLPAPER_TAGGER_DIR=${lib.escapeShellArg wallpaperDir}
  export UV_PROJECT_ENVIRONMENT="''${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-tagger/venv"
  export LD_LIBRARY_PATH="${runtimeLibraries}:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  exec ${lib.getExe uv} run --frozen --project ${./.} --python ${python312.interpreter} python ${./.}/tagger.py "$@"
''
