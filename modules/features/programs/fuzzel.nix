{
  flake.modules.homeManager.fuzzel = { pkgs, ... }: {
    home.packages = [ pkgs.fuzzel ];
  };
}
