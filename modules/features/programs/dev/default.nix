{ config, lib, ... }:
let
  inherit (config.flake) userConfigs wrappers;
in
{
  # Build the container tools directly, without evaluating a machine or its hardware.
  perSystem =
    { pkgs, ... }:
    {
      packages = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (
        lib.mapAttrs' (
          name: preferences:
          let
            wrap =
              program:
              wrappers.${program}.wrap [
                { inherit pkgs; }
                ((preferences.${program} or (_: { })) { inherit name lib pkgs; })
              ];
          in
          lib.nameValuePair "dev-${name}" (
            pkgs.buildEnv {
              name = "dev-tools";
              paths = (import ./_packages.nix { inherit pkgs; }) ++ [
                (wrap "git")
                (wrap "zed")
                pkgs.cacert
                pkgs.kitty.terminfo
                pkgs.ncurses
                pkgs.xkeyboard-config
              ];
              postBuild = ''
                mkdir -p "$out"/{usr,tmp,run,nix/store}
                ln -s /bin "$out/usr/bin"
                ln -s zeditor "$out/bin/zed"
              '';
              pathsToLink = [
                "/bin"
                "/etc/ssl/certs"
                "/share/terminfo"
                "/share/X11/xkb"
              ];
            }
          )
        ) userConfigs
      );
    };

  flake.modules.user.dev =
    { name, pkgs, ... }:
    let
      dev = pkgs.writeShellApplication {
        name = "dev";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.util-linux
        ];
        text = ''
          package=${lib.escapeShellArg "dev-${name}"}
        ''
        + builtins.readFile ./dev.sh;
      };

      launcher = pkgs.writeShellApplication {
        name = "zed";
        text = ''
          if (( $# == 0 )); then set -- .; fi
          exec ${dev}/bin/dev zeditor --foreground "$@"
        '';
      };
    in
    {
      packages = [
        dev
        launcher
        (pkgs.runCommand "dev-zed-desktop" { } ''
          mkdir -p "$out/bin" "$out/share"
          # The upstream desktop entry invokes zeditor.
          ln -s ${launcher}/bin/zed "$out/bin/zeditor"
          ln -s ${pkgs.zed-editor}/share/icons "$out/share/icons"
          ln -s ${pkgs.zed-editor}/share/applications "$out/share/applications"
        '')
      ];
    };
}
