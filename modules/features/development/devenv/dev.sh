if [[ "${1:-}" == --inside-distrobox ]]; then
  export PATH="$devenv_path:$PATH"
  shift
  project_dir=$1
  shift

  # Use the same project path as the host Nix daemon.
  cd -- "$project_dir" || {
    echo "Project directory must be shared at its host path: $project_dir" >&2
    exit 1
  }
  if [[ ! -S /nix/var/nix/daemon-socket/socket ]]; then
    echo "The host Nix daemon socket is unavailable in this container." >&2
    exit 1
  fi

  environment=(
    "HOME=$HOME" "PATH=$PATH" "SHELL=$devenv_shell"
    "NIX_REMOTE=daemon" "NIX_CONFIG=experimental-features = nix-command flakes"
    "NIX_SSL_CERT_FILE=$devenv_certs" "SSL_CERT_FILE=$devenv_certs"
  )
  # Keep session integration and the container's home without inheriting host toolchain variables.
  for variable in USER LOGNAME TERM COLORTERM TERMINFO TERMINFO_DIRS LANG LC_ALL LC_CTYPE \
    XDG_CACHE_HOME XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR \
    CONTAINER_ID container SSH_AUTH_SOCK DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS \
    http_proxy https_proxy no_proxy HTTP_PROXY HTTPS_PROXY NO_PROXY; do
    [[ ! -v "$variable" ]] || environment+=("$variable=${!variable}")
  done
  exec env -i "${environment[@]}" devenv "$@"
fi

export PATH="$host_path:$PATH"

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: dev [devenv command and arguments]

  dev init               Initialize the current project
  dev                    Enter the project's shell or the shared environment
  dev shell              Enter the development shell
  dev --profile NAME     Enter the shell with a selected profile
  dev up                 Start the project's services

The first invocation creates a reusable rootless Debian Distrobox.
EOF
  exit 0
fi

if [[ $# -eq 0 ]]; then
  set -- shell
elif [[ $# -eq 2 && ( "$1" == --profile || "$1" == -P ) ]] ||
  [[ $# -eq 1 && "$1" == --profile=* ]]; then
  set -- shell "$@"
fi

if ! command -v podman >/dev/null; then
  echo "Podman is unavailable. Enable the NixOS Podman feature first." >&2
  exit 1
fi

# Use the shared environment only when there is no project configuration or explicit source.
use_shared_config() {
  [[ -n "$shared_config" && "$1" != init ]] || return 1
  for argument in "$@"; do
    case "$argument" in
      --) break ;;
      --from|--from=*) return 1 ;;
    esac
  done

  local directory
  directory=$(pwd -P)
  while true; do
    [[ ! -f "$directory/devenv.nix" && ! -f "$directory/devenv.yaml" &&
      ! -f "$directory/devenv.local.nix" && ! -f "$directory/devenv.local.yaml" ]] || return 1
    [[ "$directory" != / ]] || return 0
    directory=$(dirname -- "$directory")
  done
}

if use_shared_config "$@"; then
  set -- --from "$shared_config" "$@"
fi

export DBX_CONTAINER_MANAGER=podman
container_name=devenv
container_data=$(realpath -m -- "${XDG_DATA_HOME:-$HOME/.local/share}/distrobox/$container_name")
container_home="$container_data/home"
mkdir -p -- "$container_home"

# Serialize container creation and reuse the container on subsequent runs.
(
  flock -x 9

  if podman container exists "$container_name"; then
    container_info=$(podman container inspect --format '{{ index .Config.Labels "manager" }}{{range .Config.Env}}{{printf "\n%s" .}}{{end}}' "$container_name")
    if [[ "$container_info" != distrobox$'\n'* ]] || ! grep -Fxq "HOME=$container_home" <<< "$container_info"; then
      echo "Container '$container_name' already exists with a different configuration." >&2
      exit 1
    fi
  else
    status=$?
    if [[ "$status" -ne 1 ]]; then
      exit "$status"
    fi

    distrobox create --yes --no-entry \
      --name "$container_name" \
      --image quay.io/toolbx-images/debian-toolbox:13 \
      --home "$container_home"
  fi
) 9>"$container_data/create.lock"

exec distrobox enter --name "$container_name" --clean-path --no-workdir -- \
  "$(realpath -- "$0")" --inside-distrobox "$(pwd -P)" "$@"
