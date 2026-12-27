{ den, ... }:
let
  inherit (den.aspects)
    role
    system
    desktop
    gaming
    services
    ;
in
{
  den.hosts.x86_64-linux = {
    yukino = {
      diskDevice = "/dev/disk/by-id/nvme-eui.000000000000000100a075244c33c582";
      keyboardLayout = "us";
      primaryOutput = "DP-2";
      sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF71Mzulg4F9wwvfYVlf6r5HcWGFAwyt1ghl1N2p3oQ7";
      users.mkiin = { };
    };

    yui = {
      diskDevice = "/dev/disk/by-id/nvme-eui.044a50126133cc87";
      keyboardLayout = "jp";
      primaryOutput = null;
      sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAzCNRBuxKzxKwXiLagtYVI21a3+vSxY+M7csr2bTEXL";
      users.mkiin = { };
    };

    iroha = {
      diskDevice = "/dev/disk/by-id/nvme-GMK_512GB_AA202608173102";
      keyboardLayout = "us";
      primaryOutput = null;
      sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEZeeUhwO/jXyTD3Ct18cpOriYuGlPuSYkEzNX/S5M7T";
      users.mkiin = { };
    };
  };

  den.aspects.yukino.includes = [
    role.base
    role.desktop
    system.greeter.sddm
    system.storage.btrfs
    system.storage.impermanence
    system.hardware.cpu.amd
    system.hardware.gpu.nvidia
    system.hardware.scx.gaming
    system.networking.wake-on-lan
    desktop.compositor.hyprland
    desktop.wallpaper.tagger
    gaming.local
    gaming.local.nikke
    gaming.local.zzz
    gaming.sunshine.host
    services.harmonia.client
    services.nextcloud.backup
  ];

  den.aspects.yui.includes = [
    role.base
    role.desktop
    system.greeter.noctalia
    system.storage.ext4
    system.hardware.cpu.amd
    system.hardware.gpu.amd
    system.hardware.backlight
    system.hardware.scx
    desktop.compositor.niri
    gaming.sunshine.client
    services.harmonia.client
  ];

  den.aspects.iroha.includes = [
    role.base
    role.server
    system.storage.btrfs
    system.storage.impermanence
    system.hardware.cpu.amd
    system.hardware.gpu.amd
    system.hardware.scx.server
    system.networking.wake-on-lan
    services.vaultwarden.server
    services.nextcloud.server
    services.github-runner
    services.harmonia.server
    services.airmonitor.server
  ];
}
