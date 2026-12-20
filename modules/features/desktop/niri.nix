{ config, ... }:
let
  inherit (config.flake.lib) userConfig;
in
{
  flake.modules.nixos.niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.programs.niri;
      desktopUsers = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
      defaultConfig = "${cfg.package.doc}/share/doc/niri/default-config.kdl";
    in
    {
      options.users.users = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submoduleWith {
            class = "user";
            shorthandOnlyDefinesConfig = true;
            modules = [
              (userConfig "niri")
              {
                options.programs.niri.configFile = lib.mkOption {
                  type = lib.types.nullOr lib.types.path;
                  default = null;
                  description = "Niri KDL file for this account.";
                };

                options.programs.niri.wallpaper = lib.mkOption {
                  type = lib.types.nullOr lib.types.path;
                  default = null;
                  description = "Wallpaper to display on all Niri outputs.";
                };
              }
            ];
          }
        );
      };

      config = {
        programs.niri = {
          enable = true;
          useNautilus = false;
        };

        environment.etc = lib.mapAttrs' (
          _: user:
          let
            file = user.programs.niri.configFile;
            inherit (user.programs.niri) wallpaper;
            source = if file == null then defaultConfig else file;
          in
          lib.nameValuePair "niri/users/${user.name}.kdl" {
            source = pkgs.runCommand "niri-${user.name}.kdl" { } ''
              cat > "$out" <<'EOF'
              include "${source}"
              ${lib.optionalString (wallpaper != null) ''
                spawn-at-startup "${lib.getExe pkgs.swaybg}" "-i" "${wallpaper}" "-m" "fill"
              ''}
              EOF
              ${lib.getExe cfg.package} validate --config "$out"
            '';
          }
        ) desktopUsers;

        environment.sessionVariables.NIRI_CONFIG = "/etc/niri/users/$USER.kdl";
        systemd.user.services.niri.environment.NIRI_CONFIG = "/etc/niri/users/%u.kdl";

        environment.systemPackages = with pkgs; [
          mako
          playerctl
          xwayland-satellite
        ];

        xdg.portal.config.niri."org.freedesktop.impl.portal.Settings" = "gtk";

        services.dbus.packages = [ pkgs.mako ];
        systemd.packages = [ pkgs.mako ];

        systemd.user.services.niri-polkit-agent = {
          description = "Polkit authentication agent for Niri";
          after = [ "niri.service" ];
          partOf = [ "niri.service" ];
          wantedBy = [ "niri.service" ];
          serviceConfig.ExecStart = lib.getExe pkgs.lxqt.lxqt-policykit;
        };
      };
    };
}
