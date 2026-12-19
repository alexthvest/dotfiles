{ config, ... }:
{
  flake.modules.user.alexthvest-mesa-shell = {
    imports = [ config.flake.modules.user.mesa-shell ];

    programs.mesa-shell.configFile = ./config.json;
  };
}
