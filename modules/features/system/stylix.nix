{ inputs, ... }:
{
  flake.modules.nixos.stylix =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];

      stylix = {
        enable = true;
        polarity = lib.mkDefault "dark";
        base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/ayu-dark.yaml";

        fonts.monospace = {
          package = lib.mkDefault pkgs.jetbrains-mono;
          name = lib.mkDefault "JetBrains Mono";
        };

        cursor = {
          package = lib.mkDefault pkgs.adwaita-icon-theme;
          name = lib.mkDefault "Adwaita";
          size = lib.mkDefault 24;
        };
      };
    };
}
