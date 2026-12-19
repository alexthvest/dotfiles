{ config, ... }:
{
  flake.modules.user.alexthvest-niri = {
    imports = [ config.flake.modules.user.niri ];

    programs.niri.configFile = ./config.kdl;
  };
}
