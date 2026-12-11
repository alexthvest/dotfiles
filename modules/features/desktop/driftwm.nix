{ inputs, ... }:
{
  flake.modules.nixos.driftwm =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.driftwm.nixosModules.default ];

      programs.driftwm.enable = true;

      environment.systemPackages = with pkgs; [
        adwaita-icon-theme
        foot
        fuzzel
        grim
        mako
        slurp
        swaylock
        wl-clipboard
        wlr-randr
      ];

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

        user.services.driftwm-polkit-agent = {
          description = "Polkit authentication agent for DriftWM";
          after = [ "driftwm.service" ];
          partOf = [ "driftwm.service" ];
          wantedBy = [ "driftwm.service" ];
          serviceConfig.ExecStart = lib.getExe pkgs.lxqt.lxqt-policykit;
        };
      };
    };
}
