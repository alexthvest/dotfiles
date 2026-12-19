{
  flake.modules.nixos.niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.niri = {
        enable = true;
        useNautilus = false;
      };

      environment.etc."niri/config.kdl".source = ./niri.kdl;
      system.checks = [
        (pkgs.runCommand "check-niri-config" { } ''
          ${lib.getExe config.programs.niri.package} validate --config ${./niri.kdl}
          touch "$out"
        '')
      ];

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
}
