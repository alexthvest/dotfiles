{
  flake.modules.homeManager.foot = { pkgs, ... }: {
    home.packages = [ pkgs.foot ];
  };
}
