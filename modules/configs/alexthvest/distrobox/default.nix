{
  flake.userConfigs.alexthvest.distrobox = { lib, ... }: {
    devenvFile = lib.mkDefault ./_devenv.nix;
  };
}
