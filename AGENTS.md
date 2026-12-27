# Repository Instructions

## Dotfiles layout

- “Ryan” refers to `ryan4yin/nix-config`, the reference for this repository's layout. When deciding where configuration belongs, inspect the corresponding files in the local checkout at `~/ghq/github.com/ryan4yin/nix-config`.

### Nix module options

- Follow the pattern in `modules/nixos/desktop/fonts.nix` for NixOS and Home Manager modules. Bind the module's configuration subtree in the outer `let` (for example, `cfg = config.modules.desktop.fonts;`). Declare options under their full `options` path in the `in` block and read their values through `cfg`, including `config = lib.mkIf cfg.enable { ... };`.

### Home Manager desktop imports

- Register Linux desktop features under `home/linux/` in the `imports` list of `home/linux/desktop.nix`, even when only one host uses the feature. Keep the feature implementation outside `home/hosts/`.
- Desktop hosts import `home/linux/desktop.nix`. Direct imports of individual `home/linux/` feature modules from `home/hosts/` are forbidden. For an optional feature, declare a default-off enable option in the module and set it on the hosts that use it. For example, `desktop.nix` imports `./nextcloud/backup-media.nix` and Yukino sets `modules.desktop.nextcloud-backup.enable = true;`.
- TODO: Add a lint check for imports from `home/hosts/` into `home/linux/`. Allow profile entry points such as `desktop.nix` and `server.nix`. Reject direct feature imports such as `../../linux/nextcloud/backup-media.nix`, and flag desktop feature modules missing from `desktop.nix`'s imports.

## Scope and packages

- Before proposing a NixOS or Home Manager package, check whether it exists in the nixpkgs revision pinned by this repository's `flake.lock`. If it has no standalone attribute, also check collection packages and how to select their components.
- If a candidate is unavailable in the pinned nixpkgs, stop that package's installation work. Do not fetch external sources or add a custom derivation without approval. Present alternatives from nixpkgs, explain their differences, and wait for the user's decision.
- Limit changes to the requested task. Do not change unrelated settings or add unrelated work.
- Do not create or edit `README.md`. It is not a work log.

## Git workflow

- Create a branch only when the user explicitly requests one. Use the current branch for work, commits, and pushes unless the user specifies another branch.

## Lua diagnostics workflow

- Use LuaLS itself to check Lua changes, rather than asking the user to transcribe editor diagnostics or provide screenshots.
- Run the following command from the repository root against saved files:

  ```sh
  lua-language-server --check=. --checklevel=Warning --check_format=pretty
  ```

- Read the reported file paths, positions, and diagnostics; fix the source; then rerun the command. Repeat until errors and warnings within the task's scope are resolved.
- Exit code `0` means the check passed; a nonzero exit code means it did not. Explicitly report any remaining unrelated diagnostics instead of claiming a clean check.
- Do not disable diagnostics, lower their severity, add blanket suppressions, or replace useful types with `any` merely to make the check pass.
- Use the shared root `.luarc.json` and the same type definitions used by the editors. If the Nix-managed `~/.local/share/nvim/lua-library` is missing or stale, address that environment issue before treating missing types as source bugs.
- Keep formatting separate from diagnostics. For Lua formatting checks, use the existing treefmt configuration:

  ```sh
  nix fmt -- --fail-on-change --formatters stylua
  ```

## Privileged commands

- Write installation guides, runbooks, and command examples for the person following them at a terminal. Use `sudo` for commands the reader runs with administrator privileges, for example `sudo nix-secrets rekey`. Reserve `pkexec` for commands the agent executes itself.

When the agent executes a command:

- When an authorized task needs administrator privileges, execute the required command yourself through `pkexec` so that the graphical polkit authentication dialog appears. The user will enter their password in that dialog.
- Do not hand an authorized operation back to the user as a `sudo` command or request their password in chat or through tool input.
- `pkexec` can change the working directory to `/root`. Resolve the executable and any repository-relative paths or flake references to absolute paths in the unprivileged shell before invoking `pkexec`.
- Keep builds under the normal user. For an authorized switch, activate the successfully built system with `pkexec` and `nixos-rebuild switch --store-path`. The `switch` flake app invokes `sudo` internally.
- If graphical authentication is unavailable or canceled, report the blocker. Do not silently fall back to a terminal password prompt.
- This authentication preference does not authorize unrelated system changes or destructive operations.

## Flake app commands

Run these commands from the repository root. The examples below are for agent execution.

```sh
# Build only.
nix run .#build -- yukino

# Apply the production configuration after a successful build.
nix run .#build -- yukino &&
  pkexec "$(command -v nixos-rebuild)" switch --store-path "$(readlink -f ./result)"

# Install minimal NixOS from the ISO. This erases the target SSD.
# Execute only when the user has explicitly authorized the installation and target disk.
pkexec "$(command -v nix)" --extra-experimental-features 'nix-command flakes' run "$PWD#install" -- \
  yukino /dev/disk/by-id/<SSD-ID>
```

The `build` and `switch` apps default to the current hostname when none is specified.
See `INSTALL.md` for installation instructions and disko dry runs.

## Communication

- Take responsibility for mistakes directly. Avoid defensive excuses or shifting responsibility onto missing verification or external circumstances.
- Explain how to correct a problem and identify the next concrete step. Keep the conversation moving toward a solution instead of stopping at a description of what went wrong.
