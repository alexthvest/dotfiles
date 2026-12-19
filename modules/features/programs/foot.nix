{
  flake.modules.user.foot =
    { pkgs, ... }:
    {
      packages = [ pkgs.foot ];
    };
}
