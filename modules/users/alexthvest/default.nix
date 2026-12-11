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
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };
}
