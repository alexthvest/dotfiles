{ config, ... }:
{
  flake.modules.user.alexthvest-devenv = {
    imports = [ config.flake.modules.user.devenv ];

    programs.devenv.sharedConfig = ./_devenv.nix;
  };
}
