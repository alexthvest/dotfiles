{
  flake.wrappers.zed =
    {
      config,
      lib,
      pkgs,
      wlib,
      ...
    }:
    {
      imports = [ wlib.modules.default ];

      options = {
        settings = lib.mkOption {
          type = wlib.types.jsonValue;
          default = { };
          description = "Zed user settings.";
        };

        extensions = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [
            "nix"
            "toml"
          ];
          description = ''
            Extension IDs to install automatically when Zed starts.
            Explicit settings.auto_install_extensions entries take precedence.
          '';
        };
      };

      config = {
        package = lib.mkDefault pkgs.zed-editor;

        constructFiles.settings = {
          format = "json";
          value = lib.recursiveUpdate (lib.optionalAttrs (config.extensions != [ ]) {
            auto_install_extensions = lib.genAttrs config.extensions (_: true);
          }) config.settings;
          relPath = "share/zed/settings.json";
        };

        # Zed supports a separate configuration directory on Linux.
        runShell = [
          ''
            export FLATPAK_XDG_CONFIG_HOME="''${XDG_CONFIG_HOME:-$HOME/.config}/zed-managed"
            ${pkgs.coreutils}/bin/mkdir -p "$FLATPAK_XDG_CONFIG_HOME/zed" || exit 1
            ${pkgs.coreutils}/bin/ln -sfnT ${lib.escapeShellArg config.constructFiles.settings.path} "$FLATPAK_XDG_CONFIG_HOME/zed/settings.json" || exit 1
          ''
        ];
      };
    };
}
