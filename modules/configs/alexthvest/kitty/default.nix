{
  flake.userConfigs.alexthvest.kitty = { lib, pkgs, ... }: {
    themeFile = lib.mkDefault "ayu";
    font = {
      name = lib.mkDefault "JetBrainsMono Nerd Font";
      size = lib.mkDefault 15;
    };

    settings = {
      window_padding_width = lib.mkDefault "10 12";
      hide_window_decorations = lib.mkDefault true;
      cursor_shape = lib.mkDefault "block";
      cursor_blink_interval = lib.mkDefault 0;
    };

    env.FONTCONFIG_FILE = lib.mkDefault (pkgs.makeFontsConf {
      fontDirectories = [ pkgs.nerd-fonts.jetbrains-mono ];
    });
  };
}
