if [[ "${1:-}" == --help || "${1:-}" == -h ]]; then
  cat <<'EOF'
Usage: dev [command [arguments...]]

  dev                    Enter the development container's shell
  dev sudo apt update    Update the container's package lists
  dev git status         Run a command in the current project directory

The first invocation creates a reusable rootless Debian Distrobox.
The host's ~/projects directory is also available as ~/projects in the container.
Running dev from your home directory opens that workspace.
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
host_projects="$HOME/projects"
container_projects="$container_home/projects"
mkdir -p -- "$container_home" "$host_projects"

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

  # Distrobox already mounts the host home at its original path.
  if [[ ! -e "$container_projects" && ! -L "$container_projects" ]]; then
    ln -s -- "$host_projects" "$container_projects"
  fi

  if [[ $# -eq 0 ]]; then
    # Let Distrobox install the image's default Bash startup files first.
    if [[ ! -f "$container_home/.bashrc" ]]; then
      distrobox enter --name "$container_name" --clean-path -- true
    fi

    cat > "$container_home/.dev-prompt.bash" <<'EOF'
if [[ $- == *i* ]]; then
  PS1='\n(dev) [\u@\h:\w]\$ '

  # Match the default NixOS Bash prompt.
  if [[ ${TERM:-dumb} != dumb || -n ${INSIDE_EMACS:-} ]]; then
    PROMPT_COLOR='1;31m'
    (( UID )) && PROMPT_COLOR='1;32m'
    PS1="\n(dev) \[\033[$PROMPT_COLOR\][\u@\h:\w]\\$\[\033[0m\] "
    if [[ -z ${INSIDE_EMACS:-} ]]; then
      PS1="\[\e]0;\u@\h: \w\a\]$PS1"
    fi
  fi
fi
EOF

    # Expand HOME when the container's Bash reads this line.
    # shellcheck disable=SC2016
    prompt_hook='source "$HOME/.dev-prompt.bash"'
    if [[ ! -f "$container_home/.bashrc" ]] || ! grep -Fxq -- "$prompt_hook" "$container_home/.bashrc"; then
      printf '\n%s\n' "$prompt_hook" >> "$container_home/.bashrc"
    fi
  fi
) 9>"$container_data/create.lock"

if [[ $# -eq 0 ]]; then
  if [[ "$PWD" == "$HOME" ]]; then
    cd -- "$host_projects" || exit
  fi

  if [[ "$container_projects" -ef "$host_projects" ]]; then
    case "$PWD" in
      "$host_projects"|"$host_projects"/*)
        cd -- "$container_projects${PWD#"$host_projects"}" || exit
        ;;
    esac
  else
    printf 'Container ~/projects already exists. Host projects are available at %s.\n' "$host_projects" >&2
  fi

  exec distrobox enter --name "$container_name" --clean-path
fi

exec distrobox enter --name "$container_name" --clean-path -- "$@"
