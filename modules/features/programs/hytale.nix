{
  flake.modules.user.hytale =
    { pkgs, ... }:
    {
      programs.flatpak.packages = [
        rec {
          appId = "com.hypixel.HytaleLauncher";
          sha256 = "sha256-8y3fa1HifHO5TryaESbtWxzsw/H+ijSE/ZQR9aa9Lwk=";
          bundle = "${pkgs.fetchurl {
            url = "https://launcher.hytale.com/builds/release/linux/amd64/hytale-launcher-latest.flatpak";
            inherit sha256;
          }}";
        }
      ];
    };
}
