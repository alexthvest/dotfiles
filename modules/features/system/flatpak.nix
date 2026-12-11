{ inputs, ... }:
{
  flake.modules.nixos.flatpak = { lib, pkgs, ... }: {
    services.flatpak.enable = true;

    xdg.portal = {
      enable = true;
      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
      config.common.default = lib.mkDefault "gtk";
    };
  };

  flake.modules.homeManager.flatpak = {
    imports = [ inputs.nix-flatpak.homeManagerModules.nix-flatpak ];
  };
}
