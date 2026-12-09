<h1 align="center">dotfiles</h1>

<p align="center">
  NixOS &amp; Home Manager configurations built with
  <a href="https://github.com/denful/den">den</a>,
  <a href="https://flake.parts">flake-parts</a>, and
  <a href="https://github.com/denful/import-tree">import-tree</a>.
</p>

<p align="center">
  <img src="assets/screen-shot/desktop.gif" alt="yukino desktop showcase — Hyprland, Noctalia, Ghostty, Neovim, and bottom" />
</p>

## Hosts

| Host | Role | Environment | Storage | Notes |
| :--- | :--- | :--- | :--- | :--- |
| `yukino` | Desktop | Hyprland + Noctalia | Btrfs + Impermanence | NVIDIA GPU, gaming |
| `yui` | Laptop | Niri + Noctalia | ext4 | AMD GPU |
| `iroha` | Server | Headless | Btrfs + Impermanence | Tailscale Serve, Vaultwarden, Nextcloud, GitHub Actions runners |

### Host connections

The hosts connect over Tailscale.

```mermaid
flowchart LR
  yuiVault["yui · rbw / Noctalia"] -->|Bitwarden| vault["iroha · Vaultwarden"]
  yukinoVault["yukino · rbw / Noctalia"] -->|Bitwarden| vault

  yuiFiles["yui · rclone"] -->|WebDAV| files["iroha · Nextcloud"]
  yukinoBackup["yukino · rclone backup"] -->|WebDAV| files

  nixClients["yui + yukino · Nix"] -->|fetch builds| harmonia["iroha · Harmonia"]
  moonlight["yui · Moonlight"] -->|streaming| sunshine["yukino · Sunshine"]
  runner["iroha · GitHub Actions runner"] -->|push yukino build| cachix["Cachix"]
```

## Structure

Every Nix file under `flake/`, `hosts/`, and `modules/` is auto-imported via `import-tree`. Aspects co-locate their NixOS, Home Manager, persistence, firewall, and secret declarations, and server-published endpoints are broadcast across hosts through `den` quirks and policies.

```text
.
├── flake.nix         # Flake entry point (flake-parts + import-tree)
├── flake/            # den schemas, quirks, policies, hosts, roles, apps, formatter
├── hosts/            # Host-specific hardware, displays, disko, and overrides
├── modules/          # Aspect-oriented den modules
│   ├── system/       # Core OS, hardware, networking, security, storage
│   ├── desktop/      # Wayland, Hyprland, Niri, Noctalia, wallpapers, apps
│   ├── development/  # Shell, editors, VCS, language toolchains, AI agents
│   ├── gaming/       # Steam, local launchers, Sunshine / Moonlight
│   └── services/     # Vaultwarden, Nextcloud, GitHub Actions runners
├── installer/        # Minimal ISO bootstrap files
├── secrets/          # Encrypted secrets managed with nix-secrets
├── wallpaper/        # Wallpaper collection
└── assets/           # Stickers and screenshots
```

## Usage

Commands default to the current hostname when `[host]` is omitted.

```sh
# Build without activating
nix run .#build -- [host]

# Build and switch
nix run .#switch -- [host]

# Deploy to a remote host over SSH / Tailscale
nix run .#remote-switch -- <host>

# Format and verify
nix fmt
nix flake check
```

For fresh and remote NixOS installations, see [INSTALL.md](INSTALL.md).
