{
  flake.modules.user.throne =
    { pkgs, ... }:
    {
      packages = [ pkgs.throne ];
    };
}
