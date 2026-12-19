{
  flake.modules.nixos.bash = {
    programs.bash.interactiveShellInit = ''
      bind -f ${./inputrc}
    '';
  };
}
