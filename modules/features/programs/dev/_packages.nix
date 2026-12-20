# Tools shared by the dev shell and Zed's integrated terminal.
{ pkgs }:
with pkgs;
[
  # General
  bashInteractive
  coreutils
  curl
  diffutils
  findutils
  gawk
  gnugrep
  gnused
  gnutar
  gzip
  ripgrep
  unzip
  which

  # Nix
  nixfmt
  nil
]
