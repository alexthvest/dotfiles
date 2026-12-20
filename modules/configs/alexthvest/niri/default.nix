{
  flake.userConfigs.alexthvest.niri = { lib, ... }: {
    configFile = lib.mkDefault ./config.kdl;
    wallpaper = lib.mkDefault ../../../../assets/wallpapers/wallhaven-jer65q.png;
  };
}
