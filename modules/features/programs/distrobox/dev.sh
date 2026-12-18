if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  cat <<'EOF'
Usage: dev [command [arguments...]]

  dev                    Enter the development container's shell
  dev sudo apt update    Update the container's package lists
  dev git status         Run a command in the current project directory

The first invocation creates a reusable rootless Debian Distrobox.
EOF
  exit 0
fi

if ! command -v podman >/dev/null; then
  echo "Podman is unavailable. Enable the NixOS Podman feature first." >&2
  exit 1
fi

export DBX_CONTAINER_MANAGER=podman
container_name=dev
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

if [[ $# -eq 0 ]]; then
  exec distrobox enter --name "$container_name" --clean-path
fi

exec distrobox enter --name "$container_name" --clean-path -- "$@"
