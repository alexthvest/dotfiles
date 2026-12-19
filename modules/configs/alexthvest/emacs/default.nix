{
  flake.userConfigs.alexthvest.emacs = { lib, pkgs, ... }: {
    package = lib.mkOverride 900 pkgs.emacs-pgtk;

    emacsPackages = lib.mkDefault (epkgs: [
      epkgs.no-littering
      epkgs.doom-themes
      epkgs.vertico
      epkgs.corfu
      epkgs.clojure-mode
      epkgs.cider
      epkgs.vterm
      epkgs.magit
      pkgs.nerd-fonts.jetbrains-mono
    ]);

    earlyConfigFile = lib.mkDefault (builtins.readFile ./early-init.el);
    configFile = lib.mkDefault (builtins.readFile ./init.el);
  };
}
