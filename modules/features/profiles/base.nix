{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.base = {
    imports = [
      nixos.bash
      nixos.openssh
      nixos.firewall
      nixos.nix
    ];
  };
}
