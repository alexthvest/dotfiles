{
  flake.modules.user.distrobox =
    { pkgs, ... }:
    let
      dev = pkgs.writeShellApplication {
        name = "dev";
        runtimeInputs = [ pkgs.distrobox ];
        text = ''
          export DBX_CONTAINER_MANAGER=podman
          box=dev
          box_home="$HOME/.local/share/distrobox/$box"
          mkdir -p "$HOME/Projects" "$box_home/Projects"
          podman container exists "$box" || {
            status=$?
            if [[ $status != 1 ]]; then exit "$status"; fi
            distrobox create --yes --name "$box" \
              --image docker.io/library/debian:stable \
              --home "$box_home" --volume "$HOME/Projects:$box_home/Projects:rw"
          }

          project="$box_home/Projects"
          if [[ $PWD == "$HOME/Projects/"* ]]; then
            project+="''${PWD#"$HOME/Projects"}"
          fi
          # Let the container shell expand its own positional argument.
          # shellcheck disable=SC2016
          exec distrobox enter --name "$box" --no-workdir --clean-path -- \
            /bin/bash -c 'cd "$1" && exec /bin/bash -i' bash "$project"
        '';
      };
    in
    {
      packages = [
        pkgs.distrobox
        dev
      ];
    };
}
