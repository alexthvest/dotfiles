{
  flake.modules.user.niri =
    { lib, ... }:
    {
      options.programs.niri.configFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Niri KDL configuration for this account.";
      };
    };

  flake.modules.nixos.niri =
    { config, lib, pkgs, ... }:
    let
      cfg = config.programs.niri;
      desktopUsers = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
      niri = lib.getExe cfg.package;
      lock = "${lib.getExe pkgs.swaylock} -f -c 000000 -kl";
      defaultConfig = "${cfg.package.doc}/share/doc/niri/default-config.kdl";
      themeConfig = config.lib.stylix.colors {
        template = pkgs.writeText "niri-theme.kdl.mustache" ''
          layout {
              background-color "${if cfg.useExternalWallpaper then "transparent" else "#{{base00-hex}}"}"
              focus-ring {
                  active-color "#{{base0D-hex}}"
                  inactive-color "#{{base03-hex}}"
              }
          }
          overview {
              backdrop-color "#{{base01-hex}}"
          }
          cursor {
              xcursor-theme ${builtins.toJSON config.stylix.cursor.name}
              xcursor-size ${toString config.stylix.cursor.size}
          }
        '';
        extension = ".kdl";
      };
    in
    {
      options.programs.niri = {
        useMako = lib.mkEnableOption "the Mako notification daemon" // {
          default = true;
        };
        useExternalWallpaper = lib.mkEnableOption "a layer-shell wallpaper behind Niri's layout";
      };

      config = {
        programs.niri = {
          enable = true;
          useNautilus = false;
        };

        environment = {
          etc = lib.mapAttrs' (
            _: user:
            let
              configFile = user.programs.niri.configFile or null;
              userConfig = if configFile == null then defaultConfig else configFile;
            in
            lib.nameValuePair "niri/users/${user.name}.kdl" {
              source = pkgs.runCommand "niri-${user.name}.kdl" { } ''
                cat > "$out" <<'EOF'
                include "${userConfig}"
                ${lib.optionalString (config.stylix.enable or false) ''include "${themeConfig}"''}
                EOF
                ${niri} validate --config "$out"
              '';
            }
          ) desktopUsers;

          sessionVariables.NIRI_CONFIG = "/etc/niri/users/$USER.kdl";
          systemPackages = with pkgs; [
            adwaita-icon-theme
            foot
            fuzzel
            grim
            playerctl
            slurp
            swayidle
            swaylock
            wl-clipboard
            xwayland-satellite
          ] ++ lib.optional cfg.useMako mako;
        };

        fonts.packages = [ pkgs.adwaita-fonts ];
        xdg.icons.fallbackCursorThemes = [ "Adwaita" ];
        xdg.portal.config.niri."org.freedesktop.impl.portal.Settings" = "gtk";

        services.dbus.packages = lib.optional cfg.useMako pkgs.mako;
        systemd = {
          packages = lib.optional cfg.useMako pkgs.mako;

          user.services.niri.environment.NIRI_CONFIG = "/etc/niri/users/%u.kdl";

          user.services.niri-polkit-agent = {
            description = "Polkit authentication agent for Niri";
            after = [ "niri.service" ];
            partOf = [ "niri.service" ];
            wantedBy = [ "niri.service" ];
            serviceConfig.ExecStart = lib.getExe pkgs.lxqt.lxqt-policykit;
          };

          user.services.niri-idle = {
            description = "Idle locking and display sleep for Niri";
            after = [ "niri.service" ];
            partOf = [ "niri.service" ];
            wantedBy = [ "niri.service" ];
            serviceConfig = {
              ExecStart = ''
                ${lib.getExe pkgs.swayidle} -w \
                  timeout 600 "${lock}" \
                  timeout 900 "${niri} msg action power-off-monitors" \
                  resume "${niri} msg action power-on-monitors" \
                  before-sleep "${lock}" \
                  lock "${lock}"
              '';
              Restart = "on-failure";
            };
          };
        };
      };
    };
}
