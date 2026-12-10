{
  flake.modules.nixos.regreet = {
    services.displayManager.regreet.enable = true;
  };
}
