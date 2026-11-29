{ config, lib, ... }:
{
  imports = [
    ../../linux/desktop.nix
    ../../base/gui/nvidia.nix
    ../../base/gui/hyprland
    ../../base/gui/themes
    ../../base/gui/desktop-apps/nikke
  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      IdentityFile = "${config.home.homeDirectory}/.ssh/oregairu-yukino";
      IdentitiesOnly = true;
    };
  };
  programs.git.signing.key = "${config.home.homeDirectory}/.ssh/oregairu-yukino.pub";

  modules.desktop.noctalia.idle = {
    lockTimeout = 900;
    screenOffTimeout = 1800;
    suspendTimeout = 3600;
  };

  modules.desktop.nextcloud-backup.enable = true;
  modules.desktop.zzz-dialogue.enable = true;
  modules.desktop.wallpaper-sync.enable = true;
  modules.desktop.wallpaper-tagger.enable = true;
  modules.desktop.hyprland.enable = true;
  wayland.windowManager.hyprland.extraLuaFiles.monitors = {
    content = ./monitors.lua;
    autoLoad = false;
  };
  wayland.windowManager.hyprland.extraConfig = lib.mkAfter (builtins.readFile ./keybinds.lua);
  services.hypridle.enable = lib.mkForce false;
  modules.desktop.nvidia.enable = true;
  modules.desktop.pyprland.enable = false;

}
