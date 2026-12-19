{ inputs, ... }:
{
  flake.modules.nixos.stylix =
    { config, lib, pkgs, ... }:
    let
      dark = config.stylix.polarity == "dark";
      gtkThemeName = "Stylix";
      gtkBaseTheme = if dark then "adw-gtk3-dark" else "adw-gtk3";
      gtkCss = config.lib.stylix.colors {
        template = "${inputs.stylix}/modules/gtk/gtk.css.mustache";
        extension = ".css";
      };
      gtkTheme = pkgs.runCommand "stylix-gtk-theme" { } ''
        mkdir -p "$out/share/themes"
        cp -rL ${pkgs.adw-gtk3}/share/themes/${gtkBaseTheme} "$out/share/themes/${gtkThemeName}"
        chmod -R u+w "$out/share/themes/${gtkThemeName}"
        shopt -s nullglob
        for css in "$out/share/themes/${gtkThemeName}"/gtk-{3,4}.0/gtk*.css; do
          cat ${gtkCss} >> "$css"
        done
      '';
      flatpakArch =
        if pkgs.stdenv.hostPlatform.isAarch64 then "aarch64" else pkgs.stdenv.hostPlatform.linuxArch;
    in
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

      # The GTK portal publishes these preferences to sandboxed Qt and Electron apps.
      programs.dconf = {
        enable = true;
        profiles.user.databases = [
          {
            settings."org/gnome/desktop/interface" = {
              color-scheme = if dark then "prefer-dark" else "prefer-light";
              gtk-theme = gtkThemeName;
            };
            locks = [
              "/org/gnome/desktop/interface/color-scheme"
              "/org/gnome/desktop/interface/gtk-theme"
            ];
          }
        ];
      };

      environment.systemPackages = [ gtkTheme ];

      # Flatpak loads GTK3 themes from its theme extensions, including local ones.
      systemd.tmpfiles.rules = lib.mkIf (config.services.flatpak.enable or false) [
        "L+ /var/lib/flatpak/extension/org.gtk.Gtk3theme.${gtkThemeName}/${flatpakArch}/3.22 - - - - ${gtkTheme}/share/themes/${gtkThemeName}/gtk-3.0"
      ];
    };
}
