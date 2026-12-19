# Repository Guidelines

## Where Changes Belong

- Put host-specific settings in `modules/machines/<host>/default.nix`. Define `flake.nixosConfigurations.<host>` and `flake.modules.nixos.machine-<host>` there. Import `./_hardware.nix` explicitly from the machine module.
- Compose shared configurations in `modules/features/profiles/`. Extend a profile when the change applies to every host that uses it. Enable host-specific features in the machine module.
- Put reusable features in `modules/features/` according to their responsibility.
  - `desktop/` contains display managers, compositors, graphics drivers, and audio services.
  - `networking/` contains firewall, remote access, and proxy services.
  - `programs/` contains application features, wrappers, and application management such as Flatpak.
  - `system/` contains core operating system features, including boot, shell, Nix, and user module infrastructure.
- Define accounts, permissions, and application imports in the machine under `users.accounts.<user> = { ... }: { imports = [ user.git ]; ... };`. The users feature forwards these definitions to `users.users`. Keeping host accounts separate lets Flatpak inspect application requests without depending on service-created users.
- Put personal preferences and native files in `modules/configs/<user>/<program>/`. The directory's `default.nix` defines `flake.userConfigs.<user>.<program>` as a function taking `{ name, lib, pkgs, ... }` and returning settings relative to `programs.<program>`. Use `lib.mkDefault` for preferences so the host can override them.

## Dendritic Module Pattern

Follow the dendritic module pattern for configuration changes. Organize reusable settings by feature and keep a feature's related flake exports together. Compose those exports in the machines, profiles, and users that need them.

- Write auto-discovered files under `modules/` as flake-parts modules. `flake.nix` delegates discovery to `import-tree`. Use underscore-prefixed names for local Nix files that should be imported explicitly, such as `_hardware.nix`.
- Export NixOS modules under `flake.modules.nixos.<name>` and per-account modules under `flake.modules.user.<name>`. Import named exports from `config.flake.modules`. The base profile provides user infrastructure. Only the desktop profile imports `nixos.flatpak`.
- Select applications by importing `user.<program>` inside the account. Define wrappers under `flake.wrappers.<program>`. The users feature generates wrapper modules that install the application and load personal settings automatically.
- For configurable applications, bind `userConfig` from the outer `config.flake.lib` and import `(userConfig "<program>")` in the user module. Missing preferences contribute empty settings. Host features such as `nixos.niri` can add the same helper and option declarations to the user submodule. Select Niri on the host and keep outputs and bindings in the personal KDL file.
- Define plain Nix application features as user modules that add to `packages`. Flatpak application features add to `programs.flatpak.packages` and can use `programs.flatpak.extensions` for native configuration files.

Follow the surrounding Nix style with two-space indentation, descriptive lowercase filenames, and role names such as `base` and `desktop` for profile exports. Use each application's native format for any managed dotfiles.

## Agent Workflow and Validation

- Check `git status --short` and inspect the module's consumers before editing. Preserve existing work. Update pinned flake inputs only intentionally and change `system.stateVersion` only for an explicit migration.
- New files must be in the Git index for the Git-backed flake to see them. Check that the evaluation includes new modules and dotfiles.
- Run `nix flake check --no-build` from the repository root to evaluate the flake. For changes affecting the desktop, run `nix build --no-link .#nixosConfigurations.alvoid-desktop.config.system.build.toplevel` to build the full configuration.
- Report which checks ran and any blockers. Run `nixos-rebuild switch` only when the user requests activation.
