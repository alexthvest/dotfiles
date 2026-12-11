# Repository Guidelines

## Where Changes Belong

- Put host-specific settings in `modules/machines/<host>/default.nix`. Define the host's flake output there and explicitly import its `_hardware.nix`.
- Compose shared configurations in `modules/profiles/`. Extend an existing profile when the change applies to every host that uses it. Enable host-specific features in the machine module.
- Put reusable features in `modules/features/`. Use `system/` for system services and settings, `programs/` for individual applications, and `home/` for shared Home Manager infrastructure such as dotfile installation.
- Keep account settings and Home Manager imports in `modules/users/<user>/default.nix`. Put managed files in that user's `.home/` or `.config/` directory, mirroring their destination paths. For example, `.home/.inputrc` becomes `~/.inputrc`.

## Dendritic Module Pattern

Follow the dendritic pattern for every configuration change. Organize settings by feature. When a feature needs both NixOS and Home Manager settings, define both module exports in the same feature file.

- Write files discovered under `modules/` as flake-parts modules. `flake.nix` delegates discovery to `import-tree`, which skips underscore-prefixed files. The discovery filter also excludes managed dotfiles under `.home/` and `.config/`.
- Export NixOS and Home Manager modules under `flake.modules.nixos.<name>` and `flake.modules.homeManager.<name>`, respectively. Keep application and service options inside the appropriate export.
- Compose modules by importing the named exports from `config.flake.modules` in the host, profile, or user module that needs them. The desktop machine imports `nixos.driftwm`, and the user module imports `homeManager.foot`. Use direct local path imports for deliberately excluded files such as `./_hardware.nix`.

Follow the surrounding Nix style, with two-space indentation, descriptive lowercase filenames, and `machine-<host>` and `profile-<role>` module names. Use each application's native format for its dotfiles.

## Agent Workflow and Validation

- Check `git status --short` and inspect the module's consumers before editing. Preserve existing work. Change `flake.lock` only for intentional input updates and change NixOS or Home Manager state versions only for explicit migrations.
- New files must be in the Git index for the Git-backed flake to see them. Check that the evaluation includes new modules and dotfiles.
- Run `nix flake check --no-build` from the repository root to evaluate the flake. For changes affecting the desktop, run `nix build --no-link .#nixosConfigurations.desktop.config.system.build.toplevel` to build the full configuration.
- Report which checks ran and any blockers. Run `nixos-rebuild switch` only when the user requests activation.
