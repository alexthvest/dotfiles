{
  flake.userConfigs.alexthvest.emacs = { lib, pkgs, ... }: {
    # Override the wrapper’s mkDefault while allowing ordinary host overrides.
    package = lib.mkOverride 900 pkgs.emacs-pgtk;
    emacsPackages = lib.mkDefault (epkgs: [
      epkgs.no-littering
      epkgs.doom-themes
      epkgs.vertico
      epkgs.corfu
      epkgs.clojure-mode
      epkgs.cider
      pkgs.jetbrains-mono
    ]);
    earlyConfigFile = lib.mkDefault (builtins.readFile ./early-init.el);
    configFile = lib.mkDefault (builtins.readFile ./init.el);
  };
}
