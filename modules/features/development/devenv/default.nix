{
  flake.modules.user.devenv =
    { config, lib, pkgs, ... }:
    let
      sharedConfig = lib.optionalString (config.programs.devenv.sharedConfig != null) (
        "path:${pkgs.writeTextFile {
          name = "shared-devenv";
          destination = "/devenv.nix";
          text = builtins.readFile config.programs.devenv.sharedConfig;
        }}"
      );

      dev = pkgs.writeShellApplication {
        name = "dev";

        runtimeEnv = with pkgs; {
          host_path = lib.makeBinPath [ coreutils distrobox gnugrep util-linux ];
          devenv_path = lib.makeBinPath [ bashInteractive coreutils devenv git nix ];
          shared_config = sharedConfig;
          devenv_shell = lib.getExe bashInteractive;
          devenv_certs = "${cacert}/etc/ssl/certs/ca-bundle.crt";
        };

        text = builtins.readFile ./dev.sh;
      };
    in
    {
      options.programs.devenv.sharedConfig = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Shared devenv configuration for projects without their own configuration.";
      };

      config.packages = [ dev ];
    };
}
