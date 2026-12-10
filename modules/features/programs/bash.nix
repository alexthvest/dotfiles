{
  flake.modules.homeManager.bash = { pkgs, ... }: {
    home.packages = [ pkgs.bashInteractive ];
  };
}
