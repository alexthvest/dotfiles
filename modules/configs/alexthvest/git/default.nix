{
  flake.userConfigs.alexthvest.git = { lib, ... }: {
    settings.user = {
      name = lib.mkDefault "alexthvest";
      email = lib.mkDefault "alexthvest@proton.me";
    };
  };
}
