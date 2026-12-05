{
  den.aspects.desktop.apps.nautilus = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.file-roller ];
        services.gvfs.enable = true;
        services.tumbler.enable = true;
      };

    homeManager =
      { pkgs, ... }:
      {
        home.sessionVariables.FILE_MANAGER = "nautilus";

        xdg.mimeApps.defaultApplications."inode/directory" = [ "org.gnome.Nautilus.desktop" ];

        home.packages = with pkgs; [
          nautilus
          ffmpegthumbnailer
        ];

        dconf.settings = {
          "org/gnome/nautilus/window-state".maximized = false;
          "org/gnome/nautilus/compression"."default-compression-format" = "zip";
          "org/gnome/nautilus/preferences" = {
            "fts-enabled" = false;
            "show-delete-permanently" = true;
            "show-image-thumbnails" = "local-only";
          };
        };
      };
  };
}
