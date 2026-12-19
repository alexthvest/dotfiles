{ config, ... }:
let
  inherit (config.flake.lib) userConfig;
in
{
  flake.modules.user.distrobox =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      session = pkgs.writeShellApplication {
        name = "dev-session";
        runtimeInputs = [
          pkgs.bashInteractive
          pkgs.nix
          pkgs.devenv
        ];
        text = ''
          if [[ $HOME != "$1" ]]; then
            echo "Container dev uses $HOME instead of $1. Check its Distrobox configuration." >&2
            exit 1
          fi
          shift
          export SHELL=${pkgs.bashInteractive}/bin/bash
          export INPUTRC=${../system/bash/inputrc}
          export NIX_REMOTE=daemon
          export NIX_CONFIG="experimental-features = nix-command flakes"
          export XDG_CONFIG_HOME="$HOME/.config" XDG_CACHE_HOME="$HOME/.cache"
          export XDG_DATA_HOME="$HOME/.local/share" XDG_STATE_HOME="$HOME/.local/state"

          cd "$HOME/Projects$1"
          shift
          if [[ $# == 0 ]]; then
            exec "$SHELL" -i
          fi

          if [[ $1 == local ]]; then
            shift
            while [[ ! -f devenv.nix ]]; do
              if [[ $PWD == "$HOME/Projects" ]]; then
                echo "No project devenv.nix found under ~/Projects" >&2
                exit 1
              fi
              cd ..
            done
          else
            export DEV_PROJECT_DIR="$PWD"
            global="$XDG_CONFIG_HOME/devenv/global"
            mkdir -p "$global"
            cd "$global"
            if [[ -e devenv.nix && ! -L devenv.nix ]]; then
              echo "Refusing to overwrite $global/devenv.nix" >&2
              exit 1
            fi
            ln -sfnT ${config.programs.distrobox.devenvFile} devenv.nix
          fi

          profiles=()
          for profile in "$@"; do
            profiles+=(--profile "$profile")
          done
          exec devenv --shell bash "''${profiles[@]}" shell
        '';
      };
      dev = pkgs.writeShellApplication {
        name = "dev";
        runtimeInputs = [ pkgs.distrobox ];
        text = ''
          if [[ ''${1-} == --help || ''${1-} == -h ]]; then
            echo "dev                   Open Bash in the dev container"
            echo "dev PROFILE...        Use global devenv profiles, for example dev go clojure"
            echo "dev local [PROFILE...]  Use the nearest project devenv.nix under ~/Projects"
            exit 0
          fi
          export DBX_CONTAINER_MANAGER=podman
          box_home="$HOME/.local/share/distrobox/dev"
          mkdir -p "$HOME/Projects" "$box_home/Projects"
          podman container exists dev || {
            status=$?
            if [[ $status != 1 ]]; then exit "$status"; fi
            distrobox create --yes --name dev \
              --image registry.fedoraproject.org/fedora-toolbox:latest \
              --home "$box_home" --volume "$HOME/Projects:$box_home/Projects:rw"
          }

          subdir=""
          if [[ $PWD == "$HOME/Projects/"* ]]; then
            subdir="''${PWD#"$HOME/Projects"}"
          fi
          exec distrobox enter --name dev --no-workdir --clean-path -- \
            ${lib.getExe session} "$box_home" "$subdir" "$@"
        '';
      };
    in
    {
      imports = [ (userConfig "distrobox") ];

      options.programs.distrobox.devenvFile = lib.mkOption {
        type = lib.types.path;
        description = "Global devenv configuration for the development container.";
      };

      config.packages = [
        pkgs.distrobox
        dev
      ];
    };
}
