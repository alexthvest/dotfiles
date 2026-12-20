{
  flake.wrappers.emacs = { lib, pkgs, wlib, ... }: {
    imports = [ wlib.wrapperModules.emacs ];

    package = lib.mkOverride 900 pkgs.emacs-pgtk;
    emacsPackages = epkgs: [
      epkgs.no-littering
      epkgs.doom-themes
      epkgs.vertico
      epkgs.corfu
      epkgs.clojure-mode
      epkgs.cider
      epkgs.vterm
      epkgs.magit
      pkgs.nerd-fonts.jetbrains-mono
    ];
  };
}
