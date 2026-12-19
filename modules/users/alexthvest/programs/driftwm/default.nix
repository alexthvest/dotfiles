{ config, ... }:
{
  flake.modules.user.alexthvest-driftwm = {
    imports = [ config.flake.modules.user.driftwm ];

    programs.driftwm.settings = builtins.fromTOML (builtins.readFile ./config.toml);
  };
}
