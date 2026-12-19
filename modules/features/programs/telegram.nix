{
  flake.modules.user.telegram = {
    programs.flatpak.packages = [ "org.telegram.desktop" ];
  };
}
