{
  flake.userConfigs.alexthvest.zed = { lib, pkgs, ... }: {
    extensions = lib.mkDefault [
      "nix"
      "toml"
    ];

    settings = lib.mkDefault (builtins.fromJSON (builtins.readFile ./settings.json));

    env.FONTCONFIG_FILE = lib.mkDefault (pkgs.makeFontsConf {
      fontDirectories = [ pkgs.jetbrains-mono ];
    });
  };
}
