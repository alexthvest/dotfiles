{ pkgs, ... }:
{
  # Keep devenv's state here while opening the shell in the selected project.
  enterShell = ''
    cd "$DEV_PROJECT_DIR"
  '';

  profiles = {
    go.module.packages = [
      pkgs.go
      pkgs.gopls
    ];

    clojure.module.packages = [
      pkgs.jdk
      pkgs.clojure
      pkgs.clojure-lsp
    ];
  };
}
