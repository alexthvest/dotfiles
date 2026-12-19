{ config, lib, ... }:
let
  inherit (config.flake) wrappers userConfigs;

  userConfig =
    program:
    {
      name,
      lib,
      pkgs,
      ...
    }:
    let
      preferences = userConfigs.${name}.${program} or (_: { });
    in
    {
      config.programs.${program} = preferences { inherit name lib pkgs; };
    };
in
{
  options.flake.userConfigs = lib.mkOption {
    type = lib.types.lazyAttrsOf (lib.types.lazyAttrsOf (lib.types.functionTo lib.types.attrs));
    default = { };
    description = "Personal settings functions keyed by username and program.";
  };

  config.flake.lib.userConfig = userConfig;

  config.flake.modules.user = lib.mapAttrs (name: wrapper: {
    imports = [
      (userConfig name)
      (wrapper.apply {
        install.optionLocation = [
          "programs"
          name
        ];

        install.modules.user =
          { config, lib, ... }:
          let
            program = config.programs.${name};
          in
          {
            config.packages = lib.mkIf program.enable [ program.wrapper ];
          };
      }).install
    ];

    programs.${name}.enable = lib.mkDefault true;
  }) wrappers;

  config.flake.modules.nixos.users =
    {
      lib,
      pkgs,
      options,
      ...
    }:
    {
      # Evaluate host accounts independently of service-created system users.
      options.users.accounts = lib.mkOption {
        type = options.users.users.type;
        default = { };
        description = "Host accounts whose application requests can enable system services.";
      };
      config.users.users = lib.mkAliasDefinitions options.users.accounts;

      options.users.users = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submoduleWith {
            class = "user";
            shorthandOnlyDefinesConfig = true;
            modules = [
              { _module.args = { inherit pkgs; }; }
            ];
          }
        );
      };
    };
}
