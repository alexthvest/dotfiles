{ config, ... }:
let
  inherit (config.flake.modules) user;
in
{
  flake.modules.nixos.alexthvest = {
    users.users.alexthvest = { ... }: {
      imports = [
        user.alexthvest-git
        user.alexthvest-emacs
        user.alexthvest-firefox
        user.foot
        user.fuzzel
        user.telegram
        user.bitwarden
        user.hytale
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };
}
