{ config, ... }:
let
  inherit (config.flake.lib) userConfig;
in
{
  flake.modules.user.firefox =
    { config, lib, ... }:
    {
      imports = [ (userConfig "firefox") ];

      options.programs.firefox.policies = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Firefox policies.json for this account's Flatpak configuration.";
      };

      config.programs.flatpak = {
        packages = [ "org.mozilla.firefox" ];

        # Flatpak mounts this user extension at /app/etc/firefox.
        extensions = lib.mkIf (config.programs.firefox.policies != null) {
          "org.mozilla.firefox.systemconfig".files."policies/policies.json" = config.programs.firefox.policies;
        };
      };
    };
}
