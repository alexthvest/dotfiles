{ config, ... }:
{
  flake.modules.user.alexthvest-firefox = {
    imports = [ config.flake.modules.user.firefox ];

    programs.firefox.policies = ./policies.json;
  };
}
