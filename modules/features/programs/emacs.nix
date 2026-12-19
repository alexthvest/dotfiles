{
  flake.wrappers.emacs = { wlib, ... }: {
    imports = [ wlib.wrapperModules.emacs ];
  };

  flake.modules.user.emacs-vterm =
    { config, pkgs, ... }:
    let
      emacs = config.programs.emacs.wrapper;
      launcher = pkgs.writeShellScriptBin "emacs-vterm" ''
        if [[ $1 == -e || $1 == -- ]]; then
          shift
        fi
        exec ${emacs}/bin/emacs --load ${./_vterm.el} -- "$@"
      '';
    in
    {
      packages = [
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
