{ config, ... }:
let
  inherit (config.flake.modules) user;
in
{
  flake.modules.user.emacs-vterm =
    { config, lib, pkgs, ... }:
    let
      emacs = config.programs.emacs;
      launcher = pkgs.writeShellScriptBin "emacs-vterm" ''
        if [[ $1 == -e || $1 == -- ]]; then
          shift
        fi
        exec ${emacs.wrapper}/bin/emacs --load ${./_vterm.el} -- "$@"
      '';
    in
    {
      imports = [ user.emacs ];

      packages = lib.mkIf emacs.enable [
        pkgs.xdg-terminal-exec
        (pkgs.writeTextDir "etc/xdg/xdg-terminals.list" "emacs-vterm.desktop\n")
        launcher
        (pkgs.makeDesktopItem {
          name = "emacs-vterm";
          desktopName = "Emacs vterm";
          exec = "emacs-vterm";
          icon = "emacs";
          categories = [ "System" "TerminalEmulator" ];
          extraConfig.X-TerminalArgExec = "-e";
        })
      ];
    };
}
