{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.profile-desktop = {
    imports = [
      nixos.profile-base
      nixos.grub
      nixos.pipewire
      nixos.home-manager
      nixos.flatpak
    ];
  };
}
