{
  flake.wrappers.git = { wlib, lib, ... }: {
    imports = [
      wlib.wrapperModules.git
    ];

    settings = {
      init.defaultBranch = lib.mkOptionDefault "master";
    };
  };
}
