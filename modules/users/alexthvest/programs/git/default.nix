{ config, ... }:
{
  flake.modules.user.alexthvest-git = {
    imports = [ config.flake.modules.user.git ];

    programs.git.settings.user = {
      name = "alexthvest";
      email = "alexthvest@proton.me";
    };
  };
}
