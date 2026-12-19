{
  flake.userConfigs.alexthvest.niri = { lib, ... }: {
    configFile = lib.mkDefault ./config.kdl;
  };
}
