{
  flake.modules.nixos.xdg-user-dirs =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.xdg-user-dirs ];

      systemd.packages = [ pkgs.xdg-user-dirs ];
      systemd.user.services.xdg-user-dirs.wantedBy = [ "graphical-session-pre.target" ];
    };
}
