{ config, ... }:
{
  flake.modules.user.alexthvest-zed =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.user.zed ];

      programs.zed = {
        extensions = [
          "nix"
          "toml"
        ];

        settings = builtins.fromJSON (builtins.readFile ./settings.json);

        env.FONTCONFIG_FILE = pkgs.makeFontsConf {
          fontDirectories = [ pkgs.jetbrains-mono ];
        };
      };
    };
}
