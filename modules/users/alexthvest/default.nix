{ config, ... }:
let
  inherit (config.flake.modules) user;
in
{
  flake.modules.nixos.alexthvest = {
    users.users.alexthvest = { ... }: {
      imports = [
        user.alexthvest-niri
        user.alexthvest-mesa-shell
        user.alexthvest-git
        user.alexthvest-zed
        user.alexthvest-emacs
        user.alexthvest-firefox
        user.telegram
        user.bitwarden
        user.hytale
        user.distrobox
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };
  };
}
