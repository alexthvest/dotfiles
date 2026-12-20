{
  flake.userConfigs.alexthvest.emacs = { lib, ... }: {
    earlyConfigFile = lib.mkDefault (builtins.readFile ./early-init.el);
    configFile = lib.mkDefault (builtins.readFile ./init.el);
  };
}
