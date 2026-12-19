{
  flake.modules.nixos.tuigreet =
    { config, lib, pkgs, ... }:
    let
      sessions = "${config.services.displayManager.sessionData.desktops}/share";
    in
    {
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings.default_session.command = lib.concatStringsSep " " ([
          (lib.getExe pkgs.tuigreet)
          "--time"
          "--remember"
          "--remember-session"
          "--sessions ${sessions}/wayland-sessions"
          "--xsessions ${sessions}/xsessions"
        ] ++ lib.optional config.programs.niri.enable "--cmd ${config.programs.niri.package}/bin/niri-session");
      };
    };
}
