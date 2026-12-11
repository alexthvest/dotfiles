{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.machine-desktop ];
  };

  flake.modules.nixos.machine-desktop = {
    imports = [
      ./_hardware.nix
      nixos.profile-desktop
      nixos.nvidia
      nixos.driftwm
      nixos.regreet
      nixos.throne
      nixos.alexthvest
    ];

    networking = {
      hostName = "desktop";
      useDHCP = true;
    };

    time = {
      timeZone = "Europe/Moscow";
      hardwareClockInLocalTime = true;
    };

    # Keep the installer's value if adopting an existing NixOS installation.
    system.stateVersion = "26.11";
  };
}
