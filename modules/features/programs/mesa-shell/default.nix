{
  flake.modules.user.mesa-shell =
    { config, lib, pkgs, ... }:
    let
      cfg = config.programs.mesa-shell;
    in
    {
      options.programs.mesa-shell.configFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Mesa-shell JSON configuration for this account.";
      };

      config.packages = [
        (pkgs.callPackage ./_package.nix { inherit (cfg) configFile; })
      ];
    };

  flake.modules.nixos.mesa-shell =
    { lib, pkgs, ... }:
    {
      programs.niri = {
        useMako = false;
        useExternalWallpaper = true;
      };

      services.upower.enable = true;
      hardware.bluetooth.enable = lib.mkDefault true;
      networking.networkmanager.enable = lib.mkDefault true;

      fonts.packages = [ pkgs.nerd-fonts.terminess-ttf ];
    };
}
