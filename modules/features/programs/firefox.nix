{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.homeManager.firefox = {
    imports = [ homeManager.flatpak ];

    services.flatpak.packages = [
      {
        appId = "org.mozilla.firefox";
        origin = "flathub";
      }
    ];
  };
}
