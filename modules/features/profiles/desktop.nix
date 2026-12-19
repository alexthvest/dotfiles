{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.desktop = {
    imports = [
      nixos.base
      nixos.grub
      nixos.pipewire
      nixos.xdg-user-dirs
      nixos.flatpak
    ];
  };
}
