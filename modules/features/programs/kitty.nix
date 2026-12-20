{
  flake.wrappers.kitty = { wlib, ... }: {
    imports = [ wlib.wrapperModules.kitty ];
  };

  flake.modules.user.kitty = { config, lib, pkgs, ... }: {
    packages = lib.mkIf config.programs.kitty.enable [
      pkgs.xdg-terminal-exec
      (pkgs.writeTextDir "etc/xdg/xdg-terminals.list" "kitty.desktop\n")
    ];
  };
}
