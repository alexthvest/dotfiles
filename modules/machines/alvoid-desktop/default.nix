{ inputs, config, ... }:
let
  inherit (config.flake.modules) nixos user;
in
{
  flake.modules.nixos.machine-alvoid-desktop = {
    imports = [
      ./_hardware.nix
      nixos.desktop
      nixos.nvidia
      nixos.tuigreet
      nixos.niri
      nixos.yazi-file-chooser
      nixos.podman
      nixos.throne
    ];

    networking.hostName = "alvoid-desktop";
    time.timeZone = "Europe/Moscow";

    users.accounts.alexthvest = { ... }: {
      imports = [
        user.fuzzel
        user.git
        user.dev
        user.kitty
        user.yazi
        user.firefox
        user.telegram
        user.bitwarden
        user.hytale
      ];

      isNormalUser = true;
      extraGroups = [ "wheel" ];
    };

    # Keep the installer's value if adopting an existing NixOS installation.
    system.stateVersion = "26.11";
  };

  flake.nixosConfigurations.alvoid-desktop = inputs.nixpkgs.lib.nixosSystem {
    modules = [ nixos.machine-alvoid-desktop ];
  };
}
