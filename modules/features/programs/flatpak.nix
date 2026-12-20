{ inputs, ... }:
{
  flake.modules.nixos.flatpak =
    {
      config,
      lib,
      options,
      pkgs,
      ...
    }:
    let
      isPathComponent =
        component:
        !(builtins.elem component [
          ""
          "."
          ".."
        ])
        && !(lib.hasInfix "/" component);

      # nix-flatpak stops at the first error. Install remote apps before standalone bundles.
      bySource = lib.partition (package: package.bundle == null) (lib.unique (
        lib.concatMap (user: user.programs.flatpak.packages) (lib.attrValues config.users.accounts)
      ));
      packages = bySource.right ++ bySource.wrong;

      userExtensions = lib.filterAttrs (_: extensions: extensions != { }) (
        lib.mapAttrs (
          _: user: lib.filterAttrs (_: extension: extension.files != { }) user.programs.flatpak.extensions
        ) config.users.accounts
      );

      extensionFilesScript =
        extension: settings:
        lib.concatStringsSep "\n" (
          lib.mapAttrsToList (target: source: ''
            install -Dm0444 -- ${lib.escapeShellArg "${source}"} "$out"/${lib.escapeShellArg "${extension}/${settings.branch}/${target}"}
          '') settings.files
        );
    in
    {
      imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

      options.users.users = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submoduleWith {
            class = "user";
            shorthandOnlyDefinesConfig = true;
            modules = [
              {
                options.programs.flatpak = {
                  packages = lib.mkOption {
                    type = options.services.flatpak.packages.type;
                    default = [ ];
                    description = "Flatpak applications requested by this account.";
                  };

                  extensions = lib.mkOption {
                    type = lib.types.addCheck (lib.types.attrsOf (
                      lib.types.submodule {
                        options = {
                          branch = lib.mkOption {
                            type = lib.types.addCheck lib.types.str isPathComponent;
                            default = "stable";
                            description = "Flatpak extension branch.";
                          };

                          files = lib.mkOption {
                            type = lib.types.addCheck (lib.types.attrsOf lib.types.path) (
                              files: lib.all (target: lib.all isPathComponent (lib.splitString "/" target)) (lib.attrNames files)
                            );
                            default = { };
                            description = "Files to include in the immutable extension, keyed by their relative paths.";
                          };
                        };
                      }
                    )) (extensions: lib.all isPathComponent (lib.attrNames extensions));
                    default = { };
                    description = "User configuration extensions keyed by extension ID.";
                  };
                };
              }
            ];
          }
        );
      };

      config = lib.mkIf (packages != [ ] || userExtensions != { }) {
        services.flatpak = {
          enable = true;
          update = {
            # Reconcile installed applications even when the saved state is unchanged.
            onActivation = true;
            auto.enable = true;
          };
          inherit packages;
        };

        systemd.services.flatpak-managed-install = {
          # Attach directly to the desktop boot target, even when default.target is bypassed.
          wantedBy = lib.mkForce [ "graphical.target" ];
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];
        };

        # A missed weekly update and the boot install must share one transaction.
        systemd.timers.flatpak-managed-install-timer.timerConfig.Unit =
          lib.mkForce "flatpak-managed-install.service";

        xdg.portal.enable = true;

        environment.etc = lib.mapAttrs' (
          name: extensions:
          lib.nameValuePair "flatpak-extensions/${name}" {
            source = pkgs.runCommand "flatpak-extensions-${name}" { } ''
              mkdir -p "$out"
              ${lib.concatStringsSep "\n" (lib.mapAttrsToList extensionFilesScript extensions)}
            '';
          }
        ) userExtensions;

        systemd.user.services = lib.mapAttrs' (
          name: extensions:
          lib.nameValuePair "flatpak-extensions-${name}" {
            description = "Install Flatpak configuration extensions for ${name}";
            wantedBy = [ "default.target" ];
            before = [ "graphical-session-pre.target" ];
            unitConfig.ConditionUser = name;

            path = [ pkgs.coreutils ];
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };

            script = ''
              set -euo pipefail

              arch=$(${lib.getExe config.services.flatpak.package} --default-arch)
              flatpak_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/flatpak"
              # Resolve policies through the active NixOS generation, including after rollbacks.
              source_dir=${lib.escapeShellArg "/run/current-system/etc/flatpak-extensions/${name}"}

              link_extension() (
                source="$source_dir/$1/$2"
                target="$flatpak_dir/extension/$1/$arch/$2"

                if [[ ! -d "$source" ]]; then
                  echo "Flatpak extension source is missing: $source" >&2
                  exit 1
                fi

                if [[ -L "$target" && "$(readlink -- "$target")" == "$source" ]]; then
                  exit 0
                fi

                mkdir -p -- "$(dirname -- "$target")"
                backup=""
                if [[ -e "$target" || -L "$target" ]]; then
                  # Preserve existing extensions, including directories from the previous module.
                  mkdir -p -- "$flatpak_dir/extension-backups"
                  backup=$(mktemp -d "$flatpak_dir/extension-backups/$1-$arch-$2.XXXXXX")
                  mv -T -- "$target" "$backup/extension"
                  echo "Saved existing Flatpak extension at $backup/extension"
                fi

                if ! ln -sT -- "$source" "$target"; then
                  if [[ -n "$backup" && ! -e "$target" && ! -L "$target" ]]; then
                    mv -T -- "$backup/extension" "$target"
                  fi
                  exit 1
                fi
              )

              ${lib.concatStringsSep "\n" (
                lib.mapAttrsToList (
                  extension: settings:
                  "link_extension ${
                    lib.escapeShellArgs [
                      extension
                      settings.branch
                    ]
                  }"
                ) extensions
              )}
            '';
          }
        ) userExtensions;
      };
    };
}
