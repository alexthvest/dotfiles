{ config, ... }:
let
  inherit (config.flake.modules) user;
in
{
  flake.modules.nixos.alexthvest = {
    users.users.alexthvest = { ... }: {
      imports = [
        user.alexthvest-git
        user.alexthvest-zed
        user.alexthvest-firefox
        user.alexthvest-devenv
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };
}
