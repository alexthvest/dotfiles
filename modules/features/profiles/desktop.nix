{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.desktop = {
    imports = [
      nixos.base
      nixos.pipewire
      nixos.users
      nixos.flatpak
      nixos.stylix
    ];
  };
}
