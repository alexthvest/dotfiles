{
  flake.modules.homeManager.dotfiles =
    { config, lib, pkgs, ... }:
    let
      userDir = ../../users + "/${config.home.username}";
      configDir = userDir + "/.config";
      extensionPath = "flatpak/extension";
      extensionDir = configDir + "/${extensionPath}";
      hostPlatform = pkgs.stdenv.hostPlatform;
      flatpakArch =
        if hostPlatform.isx86_32 then
          "i386"
        else if hostPlatform.isAarch32 then
          (if hostPlatform.isLittleEndian then "arm" else "armeb")
        else
          hostPlatform.parsed.cpu.name;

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
      directoriesIn =
        dir: lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir));

      flatpakExtensions = lib.optionalAttrs (builtins.pathExists extensionDir) (
        lib.listToAttrs (
          lib.concatMap (
            extensionId:
            let
              branchesDir = extensionDir + "/${extensionId}";
            in
            map (branch: {
              name = "${extensionPath}/${extensionId}/${flatpakArch}/${branch}";
              # Flatpak bind-mounts the directory, so its contents must be real files.
              value.source = branchesDir + "/${branch}";
            }) (directoriesIn branchesDir)
          ) (directoriesIn extensionDir)
        )
      );
    in
    {
      home.file = filesFrom (userDir + "/.home");
      xdg.configFile = lib.filterAttrs (name: _: !lib.hasPrefix "${extensionPath}/" name) (
        filesFrom configDir
      );
      xdg.dataFile = flatpakExtensions;
    };
}
