{ den, ... }:
let
  inherit (den.aspects)
    system
    desktop
    development
    services
    ;
in
{
  den.aspects.role.desktop.includes = [
    system.compat
    system.greeter.tuigreet
    system.hardware.bluetooth
    system.hardware.fwupd
    system.networking.ssh
    system.security.keyring

    desktop.wayland
    desktop.shell.noctalia
    desktop.shell.recording
    desktop.audio
    desktop.input
    desktop.appearance
    desktop.printing
    desktop.wallpaper
    desktop.wallpaper.sync
    desktop.apps.ghostty
    desktop.apps.zen
    desktop.apps.nautilus
    desktop.apps.obsidian
    desktop.apps.vesktop
    desktop.apps.media

    development.shell.fastfetch
    development.vcs.git.signing
    development.vcs.gh
    development.editor.zed
    development.agent.codex
    development.agent.opencode
    development.agent.agy
    development.agent.orca
    development.agent.skills

    services.vaultwarden.client
    services.nextcloud.client
  ];
}
