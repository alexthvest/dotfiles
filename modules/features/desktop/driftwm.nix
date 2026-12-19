{ inputs, ... }:
{
  flake.modules.user.driftwm =
    { lib, pkgs, ... }:
    {
      options.programs.driftwm.settings = lib.mkOption {
        type = (pkgs.formats.toml { }).type;
        default = { };
        description = "DriftWM settings for this account.";
      };
    };

  flake.modules.nixos.driftwm =
    { config, lib, pkgs, ... }:
    let
      cfg = config.programs.driftwm;
      toml = pkgs.formats.toml { };
      desktopUsers = lib.filterAttrs (_: user: user.isNormalUser) config.users.users;
      lock = "${lib.getExe pkgs.swaylock} -f -c 000000 -kl";
    in
    {
      imports = [ inputs.driftwm.nixosModules.default ];

      programs.driftwm.enable = true;

      environment = {
        etc = lib.mapAttrs' (
          _: user:
          let
            configFile = toml.generate "driftwm-${user.name}.toml" (user.programs.driftwm.settings or { });
          in
          lib.nameValuePair "driftwm/users/${user.name}.toml" {
            source = pkgs.runCommand "driftwm-${user.name}.toml" { } ''
              cp ${configFile} "$out"
              ${lib.getExe cfg.package} --check-config --config "$out"
            '';
          }
        ) desktopUsers;

        sessionVariables.DRIFTWM_CONFIG = "/etc/driftwm/users/$USER.toml";
        systemPackages = with pkgs; [
          adwaita-icon-theme
          foot
          fuzzel
          grim
          mako
          playerctl
          slurp
          swayidle
          swaylock
          wdisplays
          wl-clipboard
          wlopm
          wlr-randr
        ];
      };

      fonts.packages = [ pkgs.adwaita-fonts ];

      xdg = {
        icons.fallbackCursorThemes = [ "Adwaita" ];

        # GNOME Keyring adds its own portal, which overrides DriftWM's default list.
        portal = {
          extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
          wlr = {
            enable = true;
            settings.screencast = {
              chooser_type = "simple";
              chooser_cmd = "${lib.getExe pkgs.slurp} -f 'Monitor: %o' -or";
            };
          };
        };
      };

      services.dbus.packages = [ pkgs.mako ];
      systemd = {
        packages = [ pkgs.mako ];

        user.services.driftwm.environment.DRIFTWM_CONFIG = "/etc/driftwm/users/%u.toml";

        user.services.driftwm-polkit-agent = {
          description = "Polkit authentication agent for DriftWM";
          after = [ "driftwm.service" ];
          partOf = [ "driftwm.service" ];
          wantedBy = [ "driftwm.service" ];
          serviceConfig.ExecStart = lib.getExe pkgs.lxqt.lxqt-policykit;
        };

        user.services.driftwm-idle = {
          description = "Idle locking and display sleep for DriftWM";
          after = [ "driftwm.service" ];
          partOf = [ "driftwm.service" ];
          wantedBy = [ "driftwm.service" ];
          serviceConfig = {
            ExecStart = ''
              ${lib.getExe pkgs.swayidle} -w \
                timeout 600 "${lock}" \
                timeout 900 "${lib.getExe pkgs.wlopm} --off '*'" \
                resume "${lib.getExe pkgs.wlopm} --on '*'" \
                before-sleep "${lock}" \
                lock "${lock}"
            '';
            Restart = "on-failure";
          };
        };
      };
    };
}
