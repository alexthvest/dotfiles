{
  flake.userConfigs.alexthvest.firefox = { lib, ... }: {
    policies = lib.mkDefault ./policies.json;
  };
}
