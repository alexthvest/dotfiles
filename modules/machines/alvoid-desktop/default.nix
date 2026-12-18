{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.alvoid-desktop = {
    imports = [
      ./_hardware.nix
      nixos.desktop
      nixos.podman
      nixos.driftwm
      nixos.grub
      nixos.nvidia
      nixos.regreet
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
