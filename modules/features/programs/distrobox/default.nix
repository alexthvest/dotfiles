{
  flake.modules.user.distrobox =
    { pkgs, ... }:
    let
      dev = pkgs.writeShellApplication {
        name = "dev";

        runtimeInputs = with pkgs; [
          coreutils
          distrobox
          gnugrep
          util-linux
        ];

        text = builtins.readFile ./dev.sh;
      };
    in
    {
      packages = [ pkgs.distrobox dev ];
    };
}
