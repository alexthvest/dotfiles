{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.alvoid-desktop = { pkgs, ... }: {
    imports = [
      ./_hardware.nix
      nixos.desktop
      nixos.podman
      nixos.niri
      nixos.mesa-shell
      nixos.grub
      nixos.nvidia
      nixos.gdm
      nixos.throne
      nixos.alexthvest
    ];

    networking.hostName = "alvoid-desktop";

    stylix.targets.grub.enable = false;

    boot.loader.grub =
      let
        yorhaTheme = pkgs.fetchFromGitHub {
          owner = "OliveThePuffin";
          repo = "yorha-grub-theme";
          rev = "4d9cd37baf56c4f5510cc4ff61be278f11077c81";
          hash = "sha256-XVzYDwJM7Q9DvdF4ZOqayjiYpasUeMhAWWcXtnhJ0WQ=";
        };
        resolution = "2560x1440";
      in
      {
        theme = "${yorhaTheme}/yorha-${resolution}";
        gfxmodeEfi = "${resolution},auto";
      };

    time.timeZone = "Europe/Moscow";
    time.hardwareClockInLocalTime = true;

    # Keep the installer's value if adopting an existing NixOS installation.
    system.stateVersion = "26.11";
  };

  flake.nixosConfigurations.alvoid-desktop = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.alvoid-desktop ];
  };
}
