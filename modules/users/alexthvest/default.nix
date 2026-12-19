{ config, ... }:
let
  inherit (config.flake.modules) user;
in
{
  flake.modules.nixos.alexthvest = {
    users.users.alexthvest = { ... }: {
      imports = [
        user.alexthvest-driftwm
        user.alexthvest-git
        user.alexthvest-zed
        user.alexthvest-firefox
        user.telegram
        user.bitwarden
        user.throne
        user.distrobox
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };
}
