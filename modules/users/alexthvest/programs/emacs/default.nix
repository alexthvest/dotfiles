{ config, ... }:
{
  flake.modules.user.alexthvest-emacs =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.user.emacs ];

      programs.emacs = {
        package = pkgs.emacs-pgtk;
        emacsPackages = epkgs: [
          epkgs.no-littering
          epkgs.doom-themes
          epkgs.vertico
          epkgs.corfu
          epkgs.clojure-mode
          epkgs.cider
          epkgs.vterm
          pkgs.jetbrains-mono
        ];
        earlyConfigFile = builtins.readFile ./early-init.el;
        configFile = builtins.readFile ./init.el;
      };
    };
}
