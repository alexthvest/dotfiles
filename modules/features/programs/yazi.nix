{
  flake.modules.user.yazi =
    { pkgs, ... }:
    {
      packages = [
        # Directory handlers cannot rely on the caller honoring Terminal=true.
        (pkgs.runCommand "yazi-kitty" { } ''
          mkdir -p "$out/share"
          ln -s ${pkgs.yazi}/bin "$out/bin"
          ${pkgs.lndir}/bin/lndir -silent ${pkgs.yazi}/share "$out/share"
          desktop=share/applications/yazi.desktop
          unlink "$out/$desktop"
          substitute "${pkgs.yazi}/$desktop" "$out/$desktop" \
            --replace-fail 'Terminal=true' 'Terminal=false' \
            --replace-fail 'Exec=yazi %f' 'Exec=kitty -- yazi %f'
        '')
      ];
    };

  flake.modules.nixos.yazi-file-chooser =
    { lib, pkgs, ... }:
    let
      portal = pkgs.xdg-desktop-portal-termfilechooser;
    in
    {
      xdg.mime.defaultApplications."inode/directory" = "yazi.desktop";
      xdg.portal.extraPortals = [ portal ];
      # Niri explicitly selects GTK when useNautilus is disabled.
      xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce "termfilechooser";

      environment.etc."xdg/xdg-desktop-portal-termfilechooser/config".text = ''
        [filechooser]
        cmd=${portal}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
        env=TERMCMD=kitty --class=org.yazi.FileChooser --
      '';
    };
}
