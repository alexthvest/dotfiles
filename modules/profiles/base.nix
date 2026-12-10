{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.profile-base = {
    imports = [
      nixos.systemd-boot
      nixos.nix
    ];
  };
}
