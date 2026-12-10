{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.profile-server = {
    imports = [
      nixos.profile-base
    ];
  };
}
