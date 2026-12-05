let
  imageViewer = [ "org.gnome.Loupe.desktop" ];
  videoPlayer = [ "org.gnome.Showtime.desktop" ];
in
{
  den.aspects.desktop.apps.media = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          loupe
          playerctl
          showtime
          ffmpeg
        ];

        xdg.mimeApps.defaultApplications = {
          "image/*" = imageViewer;
          "image/gif" = imageViewer;
          "image/jpeg" = imageViewer;
          "image/png" = imageViewer;
          "image/webp" = imageViewer;
          "video/*" = videoPlayer;
        };
      };
  };
}
