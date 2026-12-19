{
  flake.wrappers.emacs = { wlib, ... }: {
    imports = [ wlib.wrapperModules.emacs ];
  };
}
