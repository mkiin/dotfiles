{ den, ... }:
let
  inherit (den.aspects) system development;
in
{
  den.aspects.role.base.includes = [
    system.core
    system.nix
    system.locale
    system.accounts
    system.xdg
    system.maintenance.trash
    system.hardware.kernel
    system.hardware.systemd-boot
    system.hardware.cpu.amd
    system.hardware.swap.zram
    system.hardware.power
    system.networking.networkmanager
    system.networking.resolved
    system.networking.firewall
    system.networking.tailscale
    system.networking.tailscale.ssh
    system.security.hardening
    system.security.secrets
    system.security.sudo

    development.shell.zsh
    development.vcs.git
    development.vcs.delta
    development.vcs.lazygit
    development.direnv
    development.lang.ts
    development.lang.nix
    development.lang.lua
    development.lang.python
    development.lang.cpp
    development.lang.shell
    development.editor.neovim
  ];
}
