{ den, lib, ... }:
{
  den.aspects.desktop.shell.recording = {
    nixos = {
      programs.gpu-screen-recorder.enable = true;
    };

    homeManager =
      {
        config,
        host,
        pkgs,
        ...
      }:
      let
        noctalia = lib.getExe config.programs.noctalia.package;
        recorderMenu = pkgs.writeShellScript "screen-recorder-menu" ''
          recorder() {
            ${noctalia} msg plugin mkiin/screen_recorder:service all "$@"
          }
          choice=$(printf '%s\n' Focused Region Stop | ${noctalia} dmenu -p "Screen Recorder") || exit $?
          case "$choice" in
            Focused) recorder start focused ;;
            Region) recorder start region ;;
            Stop) recorder stop && recorder replay-stop ;;
          esac
        '';
      in
      {
        home.packages = [
          pkgs.gpu-screen-recorder
          pkgs.slurp
        ];

        programs.noctalia.settings = {
          plugins = {
            enabled = [ "mkiin/screen_recorder" ];
            source = [
              {
                name = "mkiin-screen-recorder";
                kind = "git";
                location = "ssh://git@github.com/mkiin/screen-recorder.git";
                enabled = true;
              }
            ];
          };

          plugin_settings."mkiin/screen_recorder" = {
            video_source = "focused";
            replay_enabled = true;
            frame_rate = 30;
            audio_codec = "aac";
          };

          widget.screen-recorder_slate.actions.left = "exec ${recorderMenu}";
        };

        wayland.windowManager.hyprland.extraConfig = lib.mkIf (host.hasAspect den.aspects.desktop.compositor.hyprland) (
          lib.mkAfter (builtins.readFile ./_recording-hyprland-keybinds.lua)
        );
      };
  };
}
