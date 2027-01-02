{
  inputs,
  lib,
  ...
}:
let
  luaModules = [
    "vars"
    "color-scheme"
    "appearance"
    "input"
    "keybinds"
    "rules"
  ];
in
{
  den.aspects.desktop.compositor.hyprland = {
    noctalia-templates.builtin = [ "hyprland" ];

    nixos =
      { pkgs, ... }:
      let
        hyprlandPackages = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
      in
      {
        programs.hyprland = {
          enable = true;
          package = hyprlandPackages.hyprland;
          portalPackage = hyprlandPackages.xdg-desktop-portal-hyprland;
          withUWSM = true;
        };

        xdg.portal.config.hyprland.default = [
          "hyprland"
          "gtk"
        ];

        services.displayManager.defaultSession = "hyprland-uwsm";
      };

    homeManager =
      {
        config,
        host,
        osConfig,
        pkgs,
        ...
      }:
      let
        screenshotAppName = pkgs.writeShellApplication {
          name = "screenshot-app-name";
          runtimeInputs = [
            pkgs.gjs
            pkgs.steam-acf
            pkgs.systemd
          ];
          text = ''
            exec gjs -m ${pkgs.writeText "screenshot-app-name.js" ''
              import {resolveAppName} from 'file://${./_hyprland/app-name.js}';
              if (ARGV.length !== 1) throw new Error('Usage: screenshot-app-name <window-json>');
              print(resolveAppName(JSON.parse(ARGV[0])));
            ''} "$@"
          '';
        };

        screenshotWindow = pkgs.writeShellApplication {
          name = "screenshot-window-by-app";
          runtimeInputs = [
            pkgs.nushell
            osConfig.programs.hyprland.package
            config.programs.noctalia.package
            screenshotAppName
          ];
          text = ''
            exec nu --no-config-file ${./_hyprland/screenshot-window.nu} "$@"
          '';
        };
      in
      {
        home.packages = [
          pkgs.polybar-pulseaudio-control
          screenshotWindow
          screenshotAppName
        ];

        wayland.windowManager.hyprland = {
          enable = true;
          package = null;
          portalPackage = null;
          systemd.enable = false;
          configType = "lua";

          settings.config = {
            input.kb_layout = osConfig.services.xserver.xkb.layout;
            cursor.default_monitor = lib.mkIf (host.primaryOutput != null) host.primaryOutput;
          };

          extraLuaFiles = lib.genAttrs luaModules (name: {
            content = ./_hyprland/conf + "/${name}.lua";
            autoLoad = false;
          });

          extraConfig = builtins.readFile ./_hyprland/conf/hyprland.lua;
        };
      };
  };
}
