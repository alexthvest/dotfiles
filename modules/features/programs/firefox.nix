{ config, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  flake.modules.homeManager.firefox = { config, pkgs, ... }:
    let
      appId = "org.mozilla.firefox";
      arch = pkgs.stdenv.hostPlatform.parsed.cpu.name;
      policy = config.xdg.configFile."firefox/policies.json".source;
    in
    {
      imports = [ homeManager.flatpak homeManager.dotfiles ];

      services.flatpak.packages = [
        {
          inherit appId;
          origin = "flathub";
        }
      ];

      # Flatpak mounts the extension directory into the sandbox.
      xdg.dataFile."flatpak/extension/${appId}.systemconfig/${arch}/stable".source =
        pkgs.writeTextDir "policies/policies.json" (builtins.readFile policy);
    };
}
