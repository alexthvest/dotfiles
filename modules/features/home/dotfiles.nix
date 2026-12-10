{
  flake.modules.homeManager.dotfiles =
    { config, lib, ... }:
    let
      userDir = ../../users + "/${config.home.username}";

      filesFrom =
        dir:
        lib.optionalAttrs (builtins.pathExists dir) (
          lib.listToAttrs (
            map (source: {
              name = lib.removePrefix "${toString dir}/" (toString source);
              value = { inherit source; };
            }) (lib.filesystem.listFilesRecursive dir)
          )
        );
    in
    {
      home.file = filesFrom (userDir + "/.home");
      xdg.configFile = filesFrom (userDir + "/.config");
    };
}
