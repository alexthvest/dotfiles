{
  flake.modules.nixos.bash = {
    programs.bash.interactiveShellInit = ''
      bind 'set completion-ignore-case on'
    '';
  };
}
