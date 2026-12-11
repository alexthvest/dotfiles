{ config, lib, ... }:
let
  inherit (config.flake) wrappers;
in
{
  flake.modules.user = lib.mapAttrs (
    name: wrapper: {
      imports = [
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
    }
  ) wrappers;

  flake.modules.nixos.users =
    { lib, pkgs, ... }:
    {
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
