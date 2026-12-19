{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.alvoid-desktop = { lib, ... }: {
    imports = [
      ./_hardware.nix
      nixos.desktop
      nixos.niri
      nixos.grub
      nixos.nvidia
      nixos.tuigreet
      nixos.throne
      nixos.alexthvest
    ];

    networking.hostName = "alvoid-desktop";

    time.timeZone = "Europe/Moscow";
    time.hardwareClockInLocalTime = true;

    # Keep the installer's value if adopting an existing NixOS installation.
    system.stateVersion = "26.11";
  };

  flake.nixosConfigurations.alvoid-desktop = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.alvoid-desktop ];
  };
}
