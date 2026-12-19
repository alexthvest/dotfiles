{
  flake.modules.user.fuzzel =
    { pkgs, ... }:
    {
      packages = [ pkgs.fuzzel ];
    };
}
