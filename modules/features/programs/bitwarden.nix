{
  flake.modules.user.bitwarden = {
    programs.flatpak.packages = [ "com.bitwarden.desktop" ];
  };
}
